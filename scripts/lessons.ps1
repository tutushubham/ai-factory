# Lessons and review findings from every repo the factory knows.
# Usage: powershell -ExecutionPolicy Bypass -File scripts/lessons.ps1 [-Role director,qa-director] [-Find word]
#
# A lesson stays open until a "Retro:" comment on its issue names it ("covers issuecomment-<id>"):
#   a pull request link    pending while open, closed once merged, open again if dropped
#   waiting on <card URL>  pending while open, closed once completed, open again otherwise
#   local, or no change    closed
# Closed lessons are not listed; -Find searches all of them and returns the 10 newest.
[CmdletBinding(PositionalBinding = $false)]
param([string[]]$Role, [string]$Find)

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$root = Join-Path $PSScriptRoot '..'
$projects = Get-Content (Join-Path $root 'registry\projects.yml') -Raw
$modules = Get-Content (Join-Path $root 'registry\modules.yml') -Raw
$owner = [regex]::Match($projects, '(?m)^\s+owner:\s*(\S+)').Groups[1].Value
$known = @(Get-ChildItem (Join-Path $root 'agents\*.md') | ForEach-Object BaseName | Where-Object { $_ -ne '_TEMPLATE' })

$repos = @("$owner/ai-factory")
$repos += [regex]::Matches($projects, "(?m)^\s+-\s+($owner/[\w.-]+)\s*$") | ForEach-Object { $_.Groups[1].Value }
$repos += [regex]::Matches($modules, "github\.com/($owner/[\w.-]+)") | ForEach-Object { $_.Groups[1].Value }
$repos = $repos | Sort-Object -Unique

# With -File, "a,b" arrives as one string.
$Role = @($Role | ForEach-Object { $_ -split ',' } | Where-Object { $_ })

$states = @{}
function Get-LinkState($url, $query) {
    if (-not $states.ContainsKey($url)) {
        $kind = if ($url -match '/pull/') { 'pr' } else { 'issue' }
        $states[$url] = gh $kind view $url --json $query[0] --jq $query[1]
        if ($LASTEXITCODE -ne 0) { throw "could not read $url" }
    }
    $states[$url]
}

function Get-State($retro) {
    if (-not $retro) { return 'open' }
    $outcome = [regex]::Match($retro.body, 'Retro:\s*(.*)').Groups[1].Value
    if ($outcome -match '^(local|no change)\b') { return 'closed' }
    $url = [regex]::Match($outcome, 'https://github\.com/[\w.-]+/[\w.-]+/(pull|issues)/\d+').Value
    if ($url -match '/pull/') {
        switch (Get-LinkState $url @('state', '.state')) { 'MERGED' { return 'closed' } 'OPEN' { return 'pending' } }
    } elseif ($url -and $outcome -match '^waiting on\b') {
        switch (Get-LinkState $url @('state,stateReason', '.state + \" \" + .stateReason')) { 'CLOSED COMPLETED' { return 'closed' } { $_ -like 'OPEN*' } { return 'pending' } }
    }
    'open'
}

$lessons = @()
$reviews = 0
$blocking = 0
foreach ($repo in $repos) {
    $comments = @(gh api --paginate "repos/$repo/issues/comments?per_page=100" --jq '.[] | {id, issue: (.issue_url | split(\"/\") | last), at: .created_at, body} | @json' |
        ForEach-Object { $_ | ConvertFrom-Json })
    if ($LASTEXITCODE -ne 0) { throw "could not read comments of $repo" }
    foreach ($c in $comments) {
        if ($c.body -match '^\*\*Agent: Code Reviewer\*\*' -and $c.body -match 'Verdict:[^\r\n]*?blocking:\s*(\d+)') {
            $reviews++
            $blocking += [int]$Matches[1]
        }
        # In an agent's comment, anywhere outside backticks or quotes.
        $found = [regex]::Match($c.body, '(?<![`"\w])Learning\s*(\(([^)\r\n]*)\))?\**\s*:\**\s*')
        if ($c.body -notmatch '^\*\*Agent:' -or -not $found.Success) { continue }
        $for = @($found.Groups[2].Value -split ',' | ForEach-Object { $_.Trim().ToLower() -replace '\s+', '-' } | Where-Object { $known -contains $_ })
        $retro = $comments | Where-Object { $_.issue -eq $c.issue -and $_.body -match '^\*\*Agent:[^*]+\*\*\s*Retro:' -and $_.body -match "issuecomment-$($c.id)(?!\d)" } |
            Sort-Object at | Select-Object -Last 1
        $lessons += [pscustomobject]@{
            Roles = if ($for.Count) { $for } else { @('unassigned') }
            Ref   = '{0}#{1} issuecomment-{2}' -f ($repo -replace '^.*/'), $c.issue, $c.id
            At    = $c.at
            State = Get-State $retro
            Text  = ($c.body.Substring($found.Index + $found.Length) -replace '\s+', ' ')
        }
    }
}

$shown = if ($Find) { $lessons } else { @($lessons | Where-Object State -ne 'closed') }
if ($Role.Count) { $shown = @($shown | Where-Object { @($_.Roles | Where-Object { $Role -contains $_ -or $_ -eq 'unassigned' }).Count }) }
if ($Find) { $shown = @($shown | Where-Object { $_.Text -match "\b$([regex]::Escape($Find))" } | Sort-Object At | Select-Object -Last 10) }

"Lessons: {0} open, {1} pending, {2} in total. Reviews with a verdict: {3}, blocking findings: {4}" -f @($lessons | Where-Object State -eq 'open').Count, @($lessons | Where-Object State -eq 'pending').Count, $lessons.Count, $reviews, $blocking
foreach ($group in ($shown | Group-Object { $_.Roles -join ', ' } | Sort-Object Name)) {
    ""
    "[{0}]" -f $group.Name
    foreach ($l in $group.Group) {
        $t = if ($l.Text.Length -gt 300) { $l.Text.Substring(0, 300) + '...' } else { $l.Text }
        $mark = if ($l.State -eq 'open') { '' } else { " ($($l.State))" }
        "  {0}{1}: {2}" -f $l.Ref, $mark, $t
    }
}
