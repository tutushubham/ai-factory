# Lists board cards that break the factory's rules; exits 1 if any.
# Usage: powershell -ExecutionPolicy Bypass -File scripts/board-check.ps1 [-Days 2]
# Checks open cards, and cards closed in the last -Days days. -Fixture <json> checks saved cards instead (tests).
[CmdletBinding(PositionalBinding = $false)]
param([int]$Days = 2, [string]$Fixture)

. (Join-Path $PSScriptRoot '_board.ps1')
$fields = 'Project', 'Agent', 'Priority', 'Risk', 'Approval', 'Estimate', 'Task type'

function Get-Cards {
    $content = 'title body closed closedAt repository{ nameWithOwner } comments(last:60){ nodes{ url body } }'
    $cards = @(foreach ($n in (Get-BoardItems ($fields + 'Status') $content 50)) {
        $card = [ordered]@{
            Repo = $n.content.repository.nameWithOwner; Number = $n.content.number; Title = $n.content.title
            Body = "$($n.content.body)"; Closed = $n.content.closed; ClosedAt = $n.content.closedAt
            Status = $n.status.name; Comments = @($n.content.comments.nodes.body); CommentUrls = @($n.content.comments.nodes.url); Prs = @()
        }
        foreach ($f in $fields) {
            $v = $n.(($f -replace ' ').ToLower())
            $card[$f] = if ($v.name) { $v.name } elseif ($null -ne $v.number) { "$($v.number)" } else { '' }
        }
        [pscustomobject]$card
    })

    # Pull requests that mention a card, only for the cards checked, several cards to a request.
    $fragment = 'fragment refs on Issue{ timelineItems(last:30,itemTypes:[CROSS_REFERENCED_EVENT]){ nodes{ ... on CrossReferencedEvent{ source{ ... on PullRequest{ url body merged state createdAt files(first:100){ nodes{ path } } comments(last:40){ nodes{ body } } } } } } } }'
    $checked = @(Select-Checked $cards)
    $refs = $null
    for ($i = 0; $i -lt $checked.Count; $i++) {
        if ($i % 10 -eq 0) {
            $batch = for ($j = $i; $j -lt [Math]::Min($i + 10, $checked.Count); $j++) {
                $o, $r = $checked[$j].Repo -split '/'
                "c$j`: repository(owner:`"$o`",name:`"$r`"){ issue(number:$($checked[$j].Number)){ ...refs } }"
            }
            $refs = Invoke-Graph "{ $batch } $fragment"
        }
        $card = $checked[$i]
        $nodes = $refs."c$i".issue.timelineItems.nodes
        # Only pull requests that do this card's work (Closes, Fixes, Part of, Card), not ones that merely mention it.
        $mine = "(?i)\b(close[sd]?|fix(e[sd])?|resolve[sd]?|part of|card)\W+(\S*$([regex]::Escape($card.Repo))(/issues/|#)|#)$($card.Number)\b"
        $card.Prs = @($nodes.source | Where-Object { $_.url -and $_.body -match $mine } | ForEach-Object {
            [pscustomobject]@{ Url = $_.url; State = $_.state; Merged = $_.merged; Created = $_.createdAt; Files = @($_.files.nodes.path); Comments = @($_.comments.nodes.body) }
        })
    }
    $cards
}

function Select-Checked($cards) {
    $since = (Get-Date).ToUniversalTime().AddDays(-$Days)
    @($cards | Where-Object { -not $_.Closed -or ($_.ClosedAt -and ([datetime]$_.ClosedAt).ToUniversalTime() -ge $since) })
}

# A note is superseded only by a later agent note with a line
# "Supersedes issuecomment-<its id>[, issuecomment-<id>]", the ids right after the word.
function Test-Superseded($comments, $urls, $i) {
    $id = [regex]::Match("$(@($urls)[$i])", 'issuecomment-\d+$').Value
    if (-not $id) { return $false }
    $later = @($comments) | Select-Object -Skip ($i + 1)
    $ref = '(?:and[ \t]+)?(?:\S*#)?issuecomment-'
    $line = "(?m)^(\*\*Agent:[^*\r\n]+\*\*[ \t]*)?Supersedes(?:[ \t,]+$ref\d+)*[ \t,]+$ref$($id -replace '\D')(?!\d)"
    @($later | Where-Object { $_ -match '^\*\*Agent:' -and $_ -cmatch $line }).Count -gt 0
}

function Test-Note($comments, $role) { @($comments | Where-Object { $_ -match "^\*\*Agent: $role" }).Count -gt 0 }

$cards = if ($Fixture) { Get-Content $Fixture -Raw -Encoding UTF8 | ConvertFrom-Json } else { Get-Cards }
$known = @{}
$openCards = @{}
foreach ($c in $cards) {
    $known["$($c.Repo)#$($c.Number)"] = $true
    if (-not $c.Closed) { $openCards["$($c.Repo)#$($c.Number)"] = $true }
}
# The date the stage-note rules took effect (ai-factory#142).
$rulesSince = ([datetime]'2026-12-10T00:00:00Z').ToUniversalTime()

$problems = @()
$since = (Get-Date).ToUniversalTime().AddDays(-$Days)
foreach ($c in (Select-Checked $cards)) {
    $ref = "$($c.Repo -replace '^.*/')#$($c.Number)"
    $say = { param($why) $script:problems += "$ref $why  ($($c.Title.Substring(0, [Math]::Min(50, $c.Title.Length))))" }
    $done = $c.Closed -or $c.Status -eq 'Done'
    # Stage notes are due once work is up for review, so the check works as a gate before moving the card.
    $due = $done -or $c.Status -in 'Review', 'Testing' -or @($c.Prs | Where-Object { $_.Merged }).Count

    if (-not $c.Closed) {
        $empty = @($fields + 'Status' | Where-Object { -not $c.$_ })
        if ($empty.Count) { & $say "empty fields: $($empty -join ', ')" }
    }
    if ($c.Risk -and $c.Risk -ne 'high' -and $c.Title -match '(?i)\b(delet\w*|stop(s|ping)? (other )?apps?|uninstall\w*|clear(s|ing)? (the )?(cache|data)|root|shizuku|adb shell|shell access|force.?stop|sensitive permissions?|sign(ing)?|secrets?|publish\w*|release\w*)\b') {
        & $say "$($c.Risk) risk but names '$($Matches[1])' (high risk by CLAUDE.md)"
    }
    $deps = [regex]::Match($c.Body, '(?im)^[\s*_-]*(?:Dependencies|Depends on)[\s*:_-]*(.+)$').Groups[1].Value
    foreach ($d in [regex]::Matches($deps, '(?:([\w.-]+/[\w.-]+))?#(\d+)')) {
        $repo = if ($d.Groups[1].Success) { $d.Groups[1].Value } else { $c.Repo }
        if (-not $known["$repo#$($d.Groups[2].Value)"]) { & $say "dependency $($d.Value) is not a card on the board" }
    }
    if ($done) {
        for ($i = 0; $i -lt @($c.Comments).Count; $i++) {
            $note = @($c.Comments)[$i]
            # A phrase quoted on its own ('not run') mentions a note; it does not report a check.
            $unrun = '(not run|not verified|could not run|never ran|not checked)'
            if (($note -replace ('(?i)([`"''])' + $unrun + '\1')) -notmatch "(?i)\b$unrun\b") { continue }
            # Excused by a later note that supersedes it, or by an open card on the board that is not this card.
            if (Test-Superseded $c.Comments $c.CommentUrls $i) { continue }
            $open = @([regex]::Matches($note, '(?:github\.com/([\w.-]+/[\w.-]+)/issues/|([\w.-]+/[\w.-]+)?#)(\d+)') | Where-Object {
                $r = if ($_.Groups[1].Success) { $_.Groups[1].Value } elseif ($_.Groups[2].Success) { $_.Groups[2].Value } else { $c.Repo }
                $k = "$r#$($_.Groups[3].Value)"
                $k -ne "$($c.Repo)#$($c.Number)" -and $openCards[$k]
            })
            if (-not $open.Count) { & $say 'done while a note says a check did not run, with no open card for it'; break }
        }
    }

    # Stages: each role whose stage the card needed must have left its note.
    # Pull requests opened before these rules took effect are not held to them.
    $recent = @($c.Prs | Where-Object { ($_.State -ne 'CLOSED' -or $_.Merged) -and ([datetime]$_.Created).ToUniversalTime() -ge $rulesSince })
    $code = @($recent | Where-Object { @($_.Files | Where-Object { $_ -match '(?i)\.(kt|kts|java|xml|gradle|toml|properties|ps1|sh|py)$|^\.github/workflows/' }).Count })
    foreach ($pr in $code) {
        if (-not @($pr.Comments | Where-Object { $_ -match '^\*\*Agent: Code Reviewer\*\*[\s\S]{0,40}Verdict:' }).Count) { & $say "code PR without a Code Reviewer verdict on it: $($pr.Url)" }
    }
    $ui = @($recent | Where-Object { @($_.Files | Where-Object { $_ -match '(?i)/src/main/' -and $_ -match '(?i)(designsystem|/ui/|screens?/|widget|Screen\.kt$|/res/(layout|values[\w-]*/strings))' }).Count })
    if ($due -and $ui.Count -and -not (Test-Note $c.Comments 'UX/UI Designer')) { & $say 'changes what users see but has no UX/UI Designer note (design or design check)' }
    if ($due -and ($c.'Task type' -eq 'research' -or $c.Title -match '(?i)\b(plan|scope|roadmap|prd)\b') -and -not (Test-Note $c.Comments 'Product')) {
        & $say 'changes scope or plan but has no Product & Research note'
    }
}

if ($problems.Count) {
    "Board check: $($problems.Count) problem(s)"
    $problems | ForEach-Object { "  $_" }
    exit 1
}
'Board check: no problems'
