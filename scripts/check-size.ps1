# Fails when a file that agents load has outgrown its word limit. Change logs are not counted.
# Usage: powershell -ExecutionPolicy Bypass -File scripts/check-size.ps1
$ErrorActionPreference = 'Stop'
$root = Join-Path $PSScriptRoot '..'

# CLAUDE.md loads every session, a role file each time that role works, a skill when used.
$limits = @(
    @{ Path = 'CLAUDE.md'; Words = 2100 },
    @{ Path = 'agents/*.md'; Words = 700 },
    @{ Path = 'skills/*.md'; Words = 900 }
)

$over = 0
foreach ($limit in $limits) {
    $files = @(Get-ChildItem (Join-Path $root $limit.Path))
    if (-not $files.Count) { throw "nothing matches $($limit.Path)" }
    $largest = 0
    foreach ($file in $files) {
        $words = @(((Get-Content $file.FullName -Raw -Encoding UTF8) -replace '(?s)\r?\n## Change log.*$') -split '\s+' | Where-Object { $_ }).Count
        $largest = [Math]::Max($largest, $words)
        if ($words -gt $limit.Words) {
            "OVER: {0} has {1} words, limit {2}" -f $file.Name, $words, $limit.Words
            $over++
        }
    }
    "{0}: largest {1} of {2} words" -f $limit.Path, $largest, $limit.Words
}
if ($over) { exit 1 }
