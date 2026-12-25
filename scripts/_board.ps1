# Shared by the scripts here: the board named in registry/projects.yml and its GitHub queries. Dot-source it.
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$registry = Get-Content (Join-Path $PSScriptRoot '..\registry\projects.yml') -Raw
$owner = [regex]::Match($registry, '(?m)^\s+owner:\s*(\S+)').Groups[1].Value
$number = [int][regex]::Match($registry, '(?m)^\s+number:\s*(\d+)').Groups[1].Value

function Invoke-Graph($query, $variables = @{}) {
    # gh reads the request from a file: Windows PowerShell strips quotes from arguments.
    $file = [IO.Path]::GetTempFileName()
    try {
        $body = @{ query = $query; variables = $variables } | ConvertTo-Json -Depth 5
        [IO.File]::WriteAllText($file, $body, (New-Object Text.UTF8Encoding($false)))
        $result = gh api graphql --input $file
        if ($LASTEXITCODE -ne 0) { throw 'GitHub query failed' }
        ("$result" | ConvertFrom-Json).data
    } finally { Remove-Item $file -ErrorAction SilentlyContinue }
}

# Every issue on the board, with the given fields (as lowercase properties without spaces) and issue content.
function Get-BoardItems([string[]]$fields, $content, $pageSize = 100) {
    $values = ($fields | ForEach-Object {
        "$(($_ -replace ' ').ToLower()): fieldValueByName(name:`"$_`"){ ... on ProjectV2ItemFieldSingleSelectValue{ name } ... on ProjectV2ItemFieldNumberValue{ number } }"
    }) -join ' '
    $query = "query(`$owner:String!,`$number:Int!,`$cursor:String){ user(login:`$owner){ projectV2(number:`$number){ items(first:$pageSize,after:`$cursor){ pageInfo{ hasNextPage endCursor } nodes{ $values content{ ... on Issue{ number $content } } } } } } }"
    $cursor = $null
    do {
        $page = (Invoke-Graph $query @{ owner = $owner; number = $number; cursor = $cursor }).user.projectV2.items
        $page.nodes | Where-Object { $_.content.number }
        $cursor = $page.pageInfo.endCursor
    } while ($page.pageInfo.hasNextPage)
}
