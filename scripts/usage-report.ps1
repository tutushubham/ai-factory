# Board report: estimate vs actual tool calls, bugs and unrun checks per project.
# Usage: powershell -ExecutionPolicy Bypass -File scripts/usage-report.ps1 [-Days 7]
param([int]$Days = 7)

$ErrorActionPreference = 'Stop'
$registry = Get-Content (Join-Path $PSScriptRoot '..\registry\projects.yml') -Raw
$owner = [regex]::Match($registry, '(?m)^\s+owner:\s*(\S+)').Groups[1].Value
$number = [int][regex]::Match($registry, '(?m)^\s+number:\s*(\d+)').Groups[1].Value

$query = @'
query($owner:String!,$number:Int!,$cursor:String){ user(login:$owner){ projectV2(number:$number){
  items(first:100,after:$cursor){ pageInfo{ hasNextPage endCursor } nodes{
    content{ ... on Issue{ number createdAt closedAt repository{ name } } }
    status: fieldValueByName(name:"Status"){ ... on ProjectV2ItemFieldSingleSelectValue{ name } }
    project: fieldValueByName(name:"Project"){ ... on ProjectV2ItemFieldSingleSelectValue{ name } }
    estimate: fieldValueByName(name:"Estimate"){ ... on ProjectV2ItemFieldNumberValue{ number } }
    calls: fieldValueByName(name:"Calls"){ ... on ProjectV2ItemFieldNumberValue{ number } }
    type: fieldValueByName(name:"Task type"){ ... on ProjectV2ItemFieldSingleSelectValue{ name } }
  } } } } }
'@

# gh reads the request from a file: Windows PowerShell strips quotes from arguments.
$cards = @()
$cursor = $null
$file = [IO.Path]::GetTempFileName()
try {
    do {
        $body = @{ query = $query; variables = @{ owner = $owner; number = $number; cursor = $cursor } } | ConvertTo-Json -Depth 4
        [IO.File]::WriteAllText($file, $body, (New-Object Text.UTF8Encoding($false)))
        $page = (gh api graphql --input $file | ConvertFrom-Json).data.user.projectV2.items
        foreach ($n in $page.nodes) {
            $cards += [pscustomobject]@{
                Card     = '{0}#{1}' -f $n.content.repository.name, $n.content.number
                Project  = $n.project.name
                Status   = $n.status.name
                Estimate = $n.estimate.number
                Calls    = $n.calls.number
                Type     = $n.type.name
                Created  = if ($n.content.createdAt) { [datetime]$n.content.createdAt } else { $null }
                Closed   = if ($n.content.closedAt) { [datetime]$n.content.closedAt } else { $null }
            }
        }
        $cursor = $page.pageInfo.endCursor
    } while ($page.pageInfo.hasNextPage)
}
finally { Remove-Item $file -ErrorAction SilentlyContinue }

function Sum($items, $name) { [int]($items | Measure-Object -Property $name -Sum).Sum }

$since = (Get-Date).AddDays(-$Days)
"Usage report: finished in the last $Days days (tool calls)"
foreach ($group in ($cards | Group-Object Project | Sort-Object Name)) {
    $done = @($group.Group | Where-Object { $_.Status -eq 'Done' -and $_.Closed -ge $since })
    $measured = @($done | Where-Object { $_.Estimate -and $_.Calls })
    $open = @($group.Group | Where-Object { $_.Status -ne 'Done' })
    ""
    "[{0}] done: {1}, calls: {2}" -f $group.Name, $done.Count, (Sum $done 'Calls')
    if ($measured.Count) {
        $e = Sum $measured 'Estimate'
        $c = Sum $measured 'Calls'
        "  estimate {0}, actual {1}, ratio {2:N2}" -f $e, $c, ($c / $e)
    }
    $unrecorded = @($done | Where-Object { -not $_.Calls })
    if ($unrecorded.Count) { "  no Calls recorded: " + ($unrecorded.Card -join ', ') }
    $unestimated = @($open | Where-Object { -not $_.Estimate })
    "  open: {0} cards, estimated remaining {1}, without estimate {2}" -f $open.Count, (Sum $open 'Estimate'), $unestimated.Count
    $bugs = @($group.Group | Where-Object { $_.Type -eq 'bug' -and $_.Created -ge $since })
    $testing = @($group.Group | Where-Object { $_.Status -eq 'Testing' })
    "  bugs opened: {0}, waiting for checks: {1}" -f $bugs.Count, $testing.Count
}

""
"Over 1.5 times the estimate (any status):"
$over = @($cards | Where-Object { $_.Estimate -and $_.Calls -gt (1.5 * $_.Estimate) })
if ($over.Count) { $over | ForEach-Object { "  {0}: {1:N0} against {2:N0}" -f $_.Card, $_.Calls, $_.Estimate } } else { "  none" }
