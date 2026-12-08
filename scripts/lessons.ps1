# Lessons and review findings from every repo the factory knows.
# Usage: powershell -ExecutionPolicy Bypass -File scripts/lessons.ps1 [-Role code-reviewer,qa-director] [-All]
# A lesson is open until a later "Retro:" comment on the same issue.
param([string[]]$Role, [switch]$All)

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$root = Join-Path $PSScriptRoot '..'
$projects = Get-Content (Join-Path $root 'registry\projects.yml') -Raw
$modules = Get-Content (Join-Path $root 'registry\modules.yml') -Raw
$owner = [regex]::Match($projects, '(?m)^\s+owner:\s*(\S+)').Groups[1].Value

$repos = @("$owner/ai-factory")
$repos += [regex]::Matches($projects, "(?m)^\s+-\s+($owner/[\w.-]+)\s*$") | ForEach-Object { $_.Groups[1].Value }
$repos += [regex]::Matches($modules, "github\.com/($owner/[\w.-]+)") | ForEach-Object { $_.Groups[1].Value }
$repos = $repos | Sort-Object -Unique

# With -File, "a,b" arrives as one string.
$Role = @($Role | ForEach-Object { $_ -split ',' } | Where-Object { $_ })

$lessons = @()
$reviews = 0
$blocking = 0
foreach ($repo in $repos) {
    $comments = @(gh api --paginate "repos/$repo/issues/comments?per_page=100" --jq '.[] | {issue: (.issue_url | split(\"/\") | last), at: .created_at, body} | @json' |
        ForEach-Object { $_ | ConvertFrom-Json })
    if ($LASTEXITCODE -ne 0) { throw "could not read comments of $repo" }
    foreach ($c in $comments) {
        if ($c.body -match 'Verdict:[^\r\n]*?blocking:\s*(\d+)') {
            $reviews++
            $blocking += [int]$Matches[1]
        }
        # In an agent's comment, anywhere outside backticks or quotes.
        if ($c.body -match '^\*\*Agent:' -and $c.body -cmatch '(?<![`"\w])Learning\s*(\(([\w-]+)\))?\s*:\s*') {
            $for = if ($Matches[2]) { $Matches[2] } else { 'unassigned' }
            $text = $c.body.Substring($c.body.IndexOf($Matches[0]) + $Matches[0].Length)
            $done = @($comments | Where-Object { $_.issue -eq $c.issue -and $_.at -gt $c.at -and $_.body -match '^\*\*Agent:[^*]+\*\*\s*Retro:' })
            $lessons += [pscustomobject]@{
                Role  = $for
                Issue = '{0}#{1}' -f ($repo -replace '^.*/'), $c.issue
                Open  = -not $done.Count
                Text  = ($text -replace '\s+', ' ')
            }
        }
    }
}

$shown = @($lessons | Where-Object { $All -or $_.Open })
if ($Role.Count) { $shown = @($shown | Where-Object { $Role -contains $_.Role -or $_.Role -eq 'unassigned' }) }

"Lessons: {0} open of {1}. Reviews with a verdict: {2}, blocking findings: {3}" -f @($lessons | Where-Object Open).Count, $lessons.Count, $reviews, $blocking
foreach ($group in ($shown | Group-Object Role | Sort-Object Name)) {
    ""
    "[{0}]" -f $group.Name
    foreach ($l in $group.Group) {
        $t = if ($l.Text.Length -gt 300) { $l.Text.Substring(0, 300) + '...' } else { $l.Text }
        "  {0}: {1}" -f $l.Issue, $t
    }
}
