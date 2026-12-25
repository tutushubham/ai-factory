# Runs a repo's pull request checks on this machine, at a commit of its local clone.
# Usage: powershell -ExecutionPolicy Bypass -File ci/run.ps1 -Repo android-libs [-Ref my-branch] [-Publish [-Module scan]]
# The commands are read from that commit's workflows, so this cannot drift from GitHub.
# Only committed work is built. It runs on Windows: Linux-only failures are not caught.
# -Publish runs the checks, then publishes to mavenLocal (~/.m2). Never to a remote.
[CmdletBinding(PositionalBinding = $false)]
param(
    [string]$Repo, [string]$Ref = $env:REF, [switch]$Publish, [string]$Module = $env:MODULE,
    [string]$Clones = 'C:\dev', [string]$Work = 'C:\dev\jenkins\ci', [switch]$List
)

$ErrorActionPreference = 'Stop'
if (-not $Ref) { $Ref = 'HEAD' }
# Jenkins passes REF and MODULE as typed by a person.
if ($Repo -notmatch '^[A-Za-z][\w.-]*$') { throw "bad -Repo '$Repo'" }
if ($Ref -notmatch '^\w[\w./-]*$') { throw "bad -Ref '$Ref'" }
if ($Module -and $Module -notmatch '^[\w-]+$') { throw "bad -Module '$Module'" }
# C:name without a slash (Git Bash drops unquoted backslashes) would build inside the current folder.
if ($Work -notmatch '^[A-Za-z]:[\\/]\S*$') { throw "-Work must be a full path without spaces, not '$Work'" }
# Builds run repo code; they do not get this shell's credentials.
Get-ChildItem env: | Where-Object { $_.Name -match '(?i)TOKEN|SECRET|PASSWORD|API_?KEY|_PAT$|^CLAUDE|^ANTHROPIC' } |
    ForEach-Object { [Environment]::SetEnvironmentVariable($_.Name, $null) }

function Invoke-Native($exe, $arguments) {
    "> $exe $arguments"
    & $exe @arguments
    if ($LASTEXITCODE -ne 0) { throw "$exe failed with exit code $LASTEXITCODE" }
}

# A clean checkout of one commit of a local clone.
function Set-Checkout($source, $sha, $into) {
    if (-not (Test-Path (Join-Path $into '.git'))) {
        Invoke-Native git @('init', '-q', $into)
        Invoke-Native git @('-C', $into, 'config', 'core.longpaths', 'true')
    }
    Invoke-Native git @('-C', $into, 'fetch', '-q', '--no-tags', $source, $sha)
    Invoke-Native git @('-C', $into, 'checkout', '-q', '-f', '--detach', $sha)
    Invoke-Native git @('-C', $into, 'clean', '-q', '-x', '-d', '-f', '-f')
}

function Resolve-Commit($source, $ref) {
    $sha = git -C $source rev-parse --verify --quiet "$ref^{commit}"
    if ($LASTEXITCODE -ne 0) { throw "$source has no commit '$ref' (fetch it there first)" }
    $sha
}

$source = Join-Path $Clones $Repo
if (-not (Test-Path (Join-Path $source '.git'))) { throw "no clone at $source" }
$sha = Resolve-Commit $source $Ref

# Every one-line "run:" of a pull request workflow that calls Gradle or a repo script is run.
# Every other "run:" step is listed as not run, so a pass never hides one.
$commands = @()
$perModule = @()
$skipped = @()
foreach ($file in @(git -C $source ls-tree --name-only $sha .github/workflows/)) {
    $yaml = @(git -C $source show "${sha}:$file")
    if (-not ($yaml -match '^\s*(pull_request:|-\s*pull_request\s*$|on:.*\bpull_request\b)')) { continue }
    for ($i = 0; $i -lt $yaml.Count; $i++) {
        if ($yaml[$i] -notmatch '^(\s*(?:-\s+)?)run:\s*(.*)$') { continue }
        $indent = $Matches[1].Length
        $value = $Matches[2].Trim()
        if ($value -match '^[|>]') {
            while ($i + 1 -lt $yaml.Count -and ($yaml[$i + 1] -match '^\s*$' -or ($yaml[$i + 1] -replace '\S.*$').Length -gt $indent)) {
                $i++
                if ($yaml[$i].Trim()) { $skipped += $yaml[$i].Trim() }
            }
        } elseif ($value -match '^\./gradlew\s' -and $value -match '\$\{\{ matrix\.module \}\}') {
            # A job per module: run here in one go for every module the build lists.
            $perModule += $value
        } elseif ($value -match '^\./(gradlew|scripts/[\w.-]+\.ps1)(\s|$)' -and $value -notmatch '\$\{\{') {
            $commands += $value
        } else {
            $skipped += $value
        }
    }
}
if (-not $commands.Count) { throw "no command to run in the pull request workflows of $Repo at $Ref" }

"$Repo at $Ref ($sha)"
$commands | ForEach-Object { "  will run: $_" }
$perModule | ForEach-Object { "  will run for each module: $_" }
$skipped | ForEach-Object { "  not run locally: $_" }
if ($List) { return }

$dir = Join-Path $Work ($Repo + $(if ($Publish) { '-publish' } else { '-check' }))
$src = Join-Path $dir 'src'
Set-Checkout $source $sha $src
# Versions are fixed snapshots: an earlier run's artifacts must not satisfy this one.
$repository = Join-Path $dir 'm2'
if (Test-Path $repository) { Remove-Item -LiteralPath "\\?\$repository" -Recurse -Force }

# A repo that builds android-libs from source pins the commit in gradle.properties.
$properties = Join-Path $src 'gradle.properties'
if (($commands -match 'GITHUB_WORKSPACE/android-libs') -and (Test-Path $properties)) {
    $pin = [regex]::Match((Get-Content $properties -Raw), '(?m)^factoryLibs\.commit=([0-9a-f]{40})\s*$').Groups[1].Value
    if (-not $pin) { throw 'factoryLibs.commit in gradle.properties is missing or not a full commit SHA' }
    $libs = Join-Path $Clones 'android-libs'
    Set-Checkout $libs (Resolve-Commit $libs $pin) (Join-Path $dir 'android-libs')
}

if (-not $env:JAVA_TOOL_OPTIONS) { $env:JAVA_TOOL_OPTIONS = '-Djava.net.preferIPv4Stack=true' }
$workspace = $dir -replace '\\', '/'
# Checks publish into their own Maven repo, so an unverified build never reaches ~/.m2.
$isolate = "-Dmaven.repo.local=$workspace/m2"

Push-Location $src
try {
    foreach ($command in $commands) {
        $parts = @($command.Replace('$GITHUB_WORKSPACE', $workspace).Replace('"', '') -split '\s+' | Where-Object { $_ })
        $rest = @($parts | Select-Object -Skip 1)
        if ($parts[0] -eq './gradlew') {
            Invoke-Native '.\gradlew.bat' (@($rest) + '--no-daemon' + $isolate)
        } else {
            Invoke-Native powershell (@('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $parts[0]) + $rest)
        }
    }
    if ($perModule.Count) {
        $listed = .\gradlew.bat -q listModules --no-daemon $isolate
        if ($LASTEXITCODE -ne 0) { throw 'gradlew listModules failed' }
        $modules = @(("$listed" | ConvertFrom-Json) | ForEach-Object { $_ })
        if (-not $modules.Count) { throw 'listModules listed no module' }
        foreach ($name in $modules) { if ($name -notmatch '^[\w-]+$') { throw "bad module name '$name'" } }
        # One Gradle run for all modules: they share this checkout, so a run each adds only start-up time.
        foreach ($command in $perModule) {
            $parts = @($command.Replace('${{ matrix.module }}', '<module>') -split '\s+' | Where-Object { $_ } | Select-Object -Skip 1)
            # Only a task may name the module: a repeated option would keep its last value and check one module.
            if (@($parts | Where-Object { $_.Contains('<module>') -and $_ -notmatch '^:<module>:[\w-]+$' }).Count) { throw "cannot run for all modules at once: $command" }
            $arguments = @(foreach ($part in $parts) {
                    if ($part.Contains('<module>')) { $modules | ForEach-Object { $part.Replace('<module>', $_) } } else { $part }
                })
            Invoke-Native '.\gradlew.bat' ($arguments + '--no-daemon' + $isolate)
        }
    }
    if ($Publish) {
        $task = if ($Module) { ":${Module}:publishToMavenLocal" } else { 'publishToMavenLocal' }
        Invoke-Native '.\gradlew.bat' @($task, '--no-daemon')
        'Published to mavenLocal.'
    }
} finally { Pop-Location }
"PASSED: $Repo $sha ($($skipped.Count) workflow run line(s) not run locally, listed above)"
