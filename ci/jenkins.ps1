# The local Jenkins: listens on 127.0.0.1 only, lives outside every repo.
# Usage: powershell -ExecutionPolicy Bypass -File ci/jenkins.ps1 setup|start|stop|status
# setup downloads Jenkins and writes one job per repo (run it again after ci/ changes, then restart).
# No plugins are needed: the jobs are freestyle jobs that call ci/run.ps1.
param(
    [Parameter(Mandatory = $true)][ValidateSet('setup', 'start', 'stop', 'status')][string]$Action,
    [string]$Root = 'C:\dev\jenkins', [string]$Clones = 'C:\dev', [int]$Port = 8090
)

$ErrorActionPreference = 'Stop'
# Change the version here to upgrade, then run setup and restart.
$version = '2.580.3'
$war = Join-Path $Root "jenkins-$version.war"
$jenkinsHome = Join-Path $Root 'home'
$pidFile = Join-Path $Root 'jenkins.pid'
$url = "http://127.0.0.1:$Port/"

function Get-Server {
    if (-not (Test-Path $pidFile)) { return $null }
    $id = [int](Get-Content $pidFile)
    # A recycled process id must not be taken for Jenkins.
    Get-CimInstance Win32_Process -Filter "ProcessId=$id" | Where-Object { $_.CommandLine -match 'jenkins[\w.-]*\.war' }
}

function Write-Job($name, $arguments, $description, $parameters) {
    $definitions = ($parameters.GetEnumerator() | ForEach-Object {
        "<hudson.model.StringParameterDefinition><name>$($_.Key)</name><description>$($_.Value[1])</description><defaultValue>$($_.Value[0])</defaultValue><trim>true</trim></hudson.model.StringParameterDefinition>"
    }) -join ''
    $command = "powershell -NoProfile -ExecutionPolicy Bypass -File `"$Root\bin\run.ps1`" $arguments -Clones `"$Clones`" -Work `"$Root\ci`""
    $config = @"
<?xml version='1.1' encoding='UTF-8'?>
<project>
  <description>$description</description>
  <properties><hudson.model.ParametersDefinitionProperty><parameterDefinitions>$definitions</parameterDefinitions></hudson.model.ParametersDefinitionProperty></properties>
  <scm class="hudson.scm.NullSCM"/>
  <canRoam>true</canRoam>
  <concurrentBuild>false</concurrentBuild>
  <builders><hudson.tasks.BatchFile><command>$([Security.SecurityElement]::Escape($command))</command></hudson.tasks.BatchFile></builders>
</project>
"@
    $dir = Join-Path $jenkinsHome "jobs\$name"
    New-Item -ItemType Directory -Force $dir | Out-Null
    [IO.File]::WriteAllText((Join-Path $dir 'config.xml'), $config, (New-Object Text.UTF8Encoding($false)))
    "  job: $name"
}

switch ($Action) {
    'setup' {
        New-Item -ItemType Directory -Force $jenkinsHome, (Join-Path $Root 'bin') | Out-Null
        if (-not (Test-Path $war)) {
            $from = "https://get.jenkins.io/war-stable/$version/jenkins.war"
            [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
            $ProgressPreference = 'SilentlyContinue'
            Invoke-WebRequest $from -OutFile "$war.part" -UseBasicParsing
            $published = Invoke-WebRequest "$from.sha256" -UseBasicParsing
            $expected = ([Text.Encoding]::ASCII.GetString($published.RawContentStream.ToArray()) -split '\s+')[0]
            if ((Get-FileHash "$war.part" -Algorithm SHA256).Hash -ne $expected) { throw 'Jenkins checksum mismatch' }
            Move-Item "$war.part" $war
        }
        # A copy, so jobs do not depend on which checkout or worktree ran setup.
        Copy-Item (Join-Path $PSScriptRoot 'run.ps1') (Join-Path $Root 'bin\run.ps1') -Force
        $ref = @{ REF = @('HEAD', 'Branch, tag or commit of the local clone') }
        # In a worktree .git is a file: only clones get jobs.
        $repos = @(Get-ChildItem $Clones -Directory | Where-Object {
            (Test-Path (Join-Path $_.FullName '.git') -PathType Container) -and (Test-Path (Join-Path $_.FullName '.github\workflows'))
        })
        foreach ($repo in $repos) {
            $name = $repo.Name
            if (@(Get-ChildItem (Join-Path $repo.FullName '.github\workflows\*.yml') | Select-String -Pattern '^\s*pull_request:').Count) {
                Write-Job "$name-check" "-Repo $name" "Pull request checks of $name, run locally." $ref
            }
            if (Test-Path (Join-Path $repo.FullName '.github\workflows\release.yml')) {
                $with = [ordered]@{ REF = $ref.REF; MODULE = @('', 'One module, or empty for all') }
                Write-Job "$name-publish" "-Repo $name -Publish" "Checks, then publishes $name to mavenLocal." $with
            }
        }
    }
    'start' {
        if (Get-Server) { "Already running at $url"; return }
        if (-not (Test-Path $war)) { throw 'run setup first' }
        # Jenkins and its builds run code; they do not get this shell's credentials.
        Get-ChildItem env: | Where-Object { $_.Name -match '(?i)TOKEN|SECRET|PASSWORD|API_?KEY|_PAT$|^CLAUDE|^ANTHROPIC' } |
            ForEach-Object { [Environment]::SetEnvironmentVariable($_.Name, $null) }
        $env:JENKINS_HOME = $jenkinsHome
        $arguments = @('-Djava.net.preferIPv4Stack=true', '-jar', "`"$war`"", '--httpListenAddress=127.0.0.1', "--httpPort=$Port")
        $process = Start-Process java -ArgumentList $arguments -WindowStyle Hidden -PassThru `
            -RedirectStandardOutput (Join-Path $Root 'jenkins.out.log') -RedirectStandardError (Join-Path $Root 'jenkins.log')
        Set-Content $pidFile $process.Id
        $deadline = (Get-Date).AddSeconds(90)
        while (-not (Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue)) {
            if ($process.HasExited -or (Get-Date) -gt $deadline) { throw "Jenkins did not start; see $Root\jenkins.log" }
            Start-Sleep -Seconds 1
        }
        "Starting at $url (log: $Root\jenkins.log)"
        $password = Join-Path $jenkinsHome 'secrets\initialAdminPassword'
        "First run: unlock with the password in $password, choose no plugins, create your account."
    }
    'stop' {
        $server = Get-Server
        if (-not $server) { 'Not running'; return }
        & taskkill /PID $server.ProcessId /T /F | Out-Null
        Remove-Item $pidFile
        'Stopped'
    }
    'status' { if (Get-Server) { "Running at $url" } else { 'Not running' } }
}
