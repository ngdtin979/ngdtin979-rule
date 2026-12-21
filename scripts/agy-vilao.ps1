param(
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$ArgsList
)
$ErrorActionPreference = "Stop"
$ConfigDir = Join-Path $env:USERPROFILE ".config\agy-vilao-proxy"
$ShareDir = Join-Path $env:USERPROFILE ".local\share\agy-vilao-proxy"
$EnvFile = Join-Path $ConfigDir "env"
$SettingsFile = Join-Path $ConfigDir "settings.json"
$FillerScript = Join-Path $ShareDir "vilao_models_filler.py"
$ProxyScript = Join-Path $ShareDir "agy_vilao_proxy.py"
$ReportFile = Join-Path $ConfigDir "VILAO_SURVEY.md"
function Find-Python {
    $candidates = @(
        (Get-Command python -ErrorAction SilentlyContinue | Where-Object { $_.Source -notmatch "WindowsApps" } | Select-Object -First 1 -ExpandProperty Source),
        (Get-ChildItem "$env:LocalAppData\Programs\Python\Python3*\python.exe" -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName),
        "C:\Program Files\Python312\python.exe",
        "C:\Program Files\Python311\python.exe"
    )
    foreach ($candidate in $candidates) {
        if ($candidate -and (Test-Path $candidate)) {
            return $candidate
        }
    }
    throw "ERROR: Python 3 not found. Install Python 3 and retry."
}
function Find-Agy {
    if ($env:AGY_BIN -and (Test-Path $env:AGY_BIN)) {
        return $env:AGY_BIN
    }
    $command = Get-Command agy -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty Source
    if ($command) {
        return $command
    }
    $fallback = Join-Path $env:LocalAppData "agy\bin\agy.exe"
    if (Test-Path $fallback) {
        return $fallback
    }
    throw "ERROR: agy.exe not found in PATH or $fallback"
}
function Load-EnvFile {
    if (Test-Path $EnvFile) {
        Get-Content $EnvFile -Encoding UTF8 | ForEach-Object {
            $cleaned = $_ -replace "^\uFEFF", ""
            if ($cleaned -match '^\s*([A-Za-z_][A-Za-z0-9_]*)=(.*)$') {
                $keyName = $matches[1]
                $rawValue = $matches[2].Trim()
                if ($rawValue.Length -ge 2 -and (($rawValue.StartsWith('"') -and $rawValue.EndsWith('"')) -or ($rawValue.StartsWith("'") -and $rawValue.EndsWith("'")))) {
                    $rawValue = $rawValue.Substring(1, $rawValue.Length - 2)
                }
                if (-not [Environment]::GetEnvironmentVariable($keyName, "Process")) {
                    [Environment]::SetEnvironmentVariable($keyName, $rawValue, "Process")
                }
            }
        }
    }
}
Load-EnvFile
$ProxyHost = if ($env:AGY_VILAO_PROXY_HOST) { $env:AGY_VILAO_PROXY_HOST } elseif ($env:AGY_CKEY_PROXY_HOST) { $env:AGY_CKEY_PROXY_HOST } else { "127.0.0.1" }
$ProxyPort = if ($env:AGY_VILAO_PROXY_PORT) { $env:AGY_VILAO_PROXY_PORT } elseif ($env:AGY_CKEY_PROXY_PORT) { $env:AGY_CKEY_PROXY_PORT } else { "18789" }
$SyncTtlSeconds = if ($env:AGY_VILAO_SYNC_TTL_SECONDS) { $env:AGY_VILAO_SYNC_TTL_SECONDS } elseif ($env:AGY_CKEY_SYNC_TTL_SECONDS) { $env:AGY_CKEY_SYNC_TTL_SECONDS } else { "300" }
$ProxyUrl = "http://${ProxyHost}:${ProxyPort}"
[Environment]::SetEnvironmentVariable("AGY_VILAO_PROXY_HOST", $ProxyHost, "Process")
[Environment]::SetEnvironmentVariable("AGY_VILAO_PROXY_PORT", $ProxyPort, "Process")
if ($ProxyPort -eq "18789") {
    $PidFile = Join-Path $ConfigDir "proxy.pid"
    $LogFile = Join-Path $ConfigDir "proxy.log"
    $AutostartFile = Join-Path $ConfigDir "proxy.autostart"
    $SessionsDir = Join-Path $ConfigDir "sessions"
} else {
    $PidFile = Join-Path $ConfigDir "proxy-${ProxyPort}.pid"
    $LogFile = Join-Path $ConfigDir "proxy-${ProxyPort}.log"
    $AutostartFile = Join-Path $ConfigDir "proxy-${ProxyPort}.autostart"
    $SessionsDir = Join-Path $ConfigDir "sessions-${ProxyPort}"
}
function Test-ProxyHealth {
    $client = New-Object System.Net.Sockets.TcpClient
    try {
        $async = $client.BeginConnect($ProxyHost, [int]$ProxyPort, $null, $null)
        if (-not $async.AsyncWaitHandle.WaitOne(150)) {
            return $false
        }
        $client.EndConnect($async)
    } catch {
        return $false
    } finally {
        $client.Close()
    }
    try {
        $request = [System.Net.WebRequest]::Create("$ProxyUrl/health")
        $request.Proxy = $null
        $request.Timeout = 1500
        $response = $request.GetResponse()
        $status = [int]$response.StatusCode
        $response.Close()
        return ($status -eq 200)
    } catch {
        return $false
    }
}
function Get-RemainingSessionCount {
    $count = 0
    if (Test-Path $SessionsDir) {
        Get-ChildItem -Path $SessionsDir -Filter "*.pid" -ErrorAction SilentlyContinue | ForEach-Object {
            $leasePidText = (Get-Content $_.FullName -ErrorAction SilentlyContinue | Select-Object -First 1)
            if ($leasePidText -and ($leasePidText.Trim() -match '^\d+$')) {
                $leasePid = [int]$leasePidText.Trim()
                $proc = Get-Process -Id $leasePid -ErrorAction SilentlyContinue
                if ($proc) {
                    $count++
                } else {
                    Remove-Item $_.FullName -Force -ErrorAction SilentlyContinue
                }
            } else {
                Remove-Item $_.FullName -Force -ErrorAction SilentlyContinue
            }
        }
    }
    return $count
}
function Start-Proxy {
    New-Item -ItemType Directory -Force -Path $ConfigDir | Out-Null
    if (Test-ProxyHealth) {
        return
    }
    $pythonBin = Find-Python
    $process = Start-Process -FilePath $pythonBin -ArgumentList "`"$ProxyScript`"" -RedirectStandardOutput $LogFile -RedirectStandardError "$LogFile.err" -WindowStyle Hidden -PassThru
    [System.IO.File]::WriteAllText($PidFile, "$($process.Id)", [System.Text.Encoding]::ASCII)
    for ($attempt = 0; $attempt -lt 25; $attempt++) {
        if ($process.HasExited) {
            break
        }
        Start-Sleep -Milliseconds 200
        if (Test-ProxyHealth) {
            return
        }
    }
    throw "ERROR: agy-vilao proxy failed to become healthy on $ProxyUrl. Check $LogFile and $LogFile.err"
}
function Stop-Proxy {
    if (Test-Path $PidFile) {
        $pidText = (Get-Content $PidFile -ErrorAction SilentlyContinue | Select-Object -First 1)
        if ($pidText -and ($pidText.Trim() -match '^\d+$')) {
            Stop-Process -Id ([int]$pidText.Trim()) -Force -ErrorAction SilentlyContinue
        }
        Remove-Item $PidFile -Force -ErrorAction SilentlyContinue
    }
    Remove-Item $AutostartFile -Force -ErrorAction SilentlyContinue
}
function Invoke-SyncModels {
    param([string[]]$ExtraArgs)
    $pythonBin = Find-Python
    $syncArgs = @($FillerScript, "--print-table", "--write-report", $ReportFile)
    if ($ExtraArgs) {
        $syncArgs += $ExtraArgs
    }
    & $pythonBin @syncArgs
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }
}
function Ensure-SettingsFresh {
    $pythonBin = Find-Python
    & $pythonBin $FillerScript --refresh-if-stale $SyncTtlSeconds --fast-sync
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }
}
function Ensure-SettingsReady {
    $pythonBin = Find-Python
    if (-not (Test-Path $SettingsFile)) {
        & $pythonBin $FillerScript --refresh-if-stale $SyncTtlSeconds --fast-sync
        if ($LASTEXITCODE -ne 0) {
            exit $LASTEXITCODE
        }
    } else {
        try {
            & $pythonBin $FillerScript --refresh-if-stale $SyncTtlSeconds --fast-sync *> $null
        } catch {
        }
    }
}
function Resolve-LaunchModel {
    param([string]$RawModel)
    $custom = @{}
    $defaultModel = ""
    if (Test-Path $SettingsFile) {
        try {
            $data = Get-Content $SettingsFile -Raw -Encoding UTF8 | ConvertFrom-Json
            if ($data.customModelsConfig -and $data.customModelsConfig.customModels) {
                $data.customModelsConfig.customModels.PSObject.Properties | ForEach-Object {
                    $custom[$_.Name] = $_.Value
                }
            }
            if ($data.model) {
                $defaultModel = ([string]$data.model).Trim()
            }
        } catch {
        }
    }
    $target = if ($RawModel) { $RawModel } else { $defaultModel }
    if (-not $target) {
        return ""
    }
    if ($target -match '^(gemini-api://|blade:|evergreen:|beyond-api://)') {
        return $target
    }
    if ($target -match '^gemini-[0-9].*-(low|medium|high|xhigh)$') {
        return $target
    }
    if ($custom.ContainsKey($target)) {
        return $target
    }
    foreach ($entry in $custom.Values) {
        if ($entry -and ([string]$entry.label) -eq $target) {
            return $target
        }
    }
    return "gemini-api://$target"
}
function Show-Status {
    if (Test-ProxyHealth) {
        Write-Host "PROXY: running at $ProxyUrl"
        try {
            Write-Host ((Invoke-WebRequest -Uri "$ProxyUrl/health" -TimeoutSec 2 -UseBasicParsing).Content)
        } catch {
        }
    } else {
        Write-Host "PROXY: stopped"
    }
    Write-Host "ACTIVE_SESSIONS: $(Get-RemainingSessionCount)"
    if (Test-Path $SettingsFile) {
        Write-Host "SETTINGS: $SettingsFile"
        try {
            $data = Get-Content $SettingsFile -Raw -Encoding UTF8 | ConvertFrom-Json
            $modelCount = if ($data.customModelsConfig -and $data.customModelsConfig.customModels) { ($data.customModelsConfig.customModels.PSObject.Properties | Measure-Object).Count } else { 0 }
            Write-Host "DEFAULT_MODEL: $($data.model)"
            Write-Host "MODELS_COUNT: $modelCount"
        } catch {
        }
    } else {
        Write-Host "SETTINGS: missing ($SettingsFile)"
    }
}
function Set-ApiKey {
    param([string[]]$SubArgs)
    $runSync = $true
    $positionalKey = ""
    $cliUpstream = ""
    for ($i = 0; $i -lt $SubArgs.Count; $i++) {
        $arg = $SubArgs[$i]
        if ($arg -eq "--no-sync") {
            $runSync = $false
        } elseif ($arg -eq "--upstream" -and ($i + 1) -lt $SubArgs.Count) {
            $cliUpstream = $SubArgs[$i + 1]
            $i++
        } elseif ($arg.StartsWith("--upstream=")) {
            $cliUpstream = $arg.Substring(11)
        } elseif (-not $positionalKey) {
            $positionalKey = $arg
        }
    }
    $inputKey = ""
    if ($positionalKey) {
        $inputKey = $positionalKey
    } elseif ([Console]::IsInputRedirected) {
        $inputKey = [Console]::In.ReadToEnd()
    } else {
        $secureInput = Read-Host "Enter Vilao API key (sk-...)" -AsSecureString
        $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secureInput)
        try {
            $inputKey = [Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr)
        } finally {
            [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
        }
    }
    $inputKey = ($inputKey -replace '[\r\n]', '').Trim()
    if (-not $inputKey -or $inputKey -eq "sk-YOUR_VILAO_API_KEY" -or $inputKey -eq "sk-YOUR_CKEY_API_KEY") {
        throw "ERROR: Invalid or empty Vilao API key."
    }
    if (-not $inputKey.StartsWith("sk-")) {
        throw "ERROR: Vilao API key must start with sk-."
    }
    if ($inputKey.Length -lt 10 -or $inputKey -notmatch '^[A-Za-z0-9._-]+$') {
        throw "ERROR: Vilao API key format is invalid."
    }
    $upstreamBase = if ($cliUpstream) { $cliUpstream } elseif ($env:VILAO_UPSTREAM_BASE) { $env:VILAO_UPSTREAM_BASE } else { "https://api.vilao.ai" }
    $upstreamBase = $upstreamBase.TrimEnd('/')
    if ($upstreamBase.EndsWith('/v1')) {
        $upstreamBase = $upstreamBase.Substring(0, $upstreamBase.Length - 3).TrimEnd('/')
    }
    if (-not $upstreamBase) {
        $upstreamBase = "https://api.vilao.ai"
    }
    New-Item -ItemType Directory -Force -Path $ConfigDir | Out-Null
    $envLines = @(
        "VILAO_API_KEY=`"$inputKey`"",
        "VILAO_UPSTREAM_BASE=`"$upstreamBase`"",
        "AGY_VILAO_PROXY_HOST=`"$ProxyHost`"",
        "AGY_VILAO_PROXY_PORT=`"$ProxyPort`""
    )
    $optionalVars = @(
        "AGY_VILAO_PROTOCOL", "AGY_VILAO_MAX_CONTEXT", "AGY_VILAO_UPSTREAM_TIMEOUT",
        "AGY_VILAO_FAILOVER", "AGY_VILAO_COOLDOWN_SECONDS", "AGY_VILAO_MAX_RETRY_WAIT",
        "AGY_VILAO_MIN_INTERVAL_MS", "AGY_VILAO_FALLBACK_MODELS", "AGY_VILAO_LITE_MODEL",
        "AGY_VILAO_FLASH_MODEL", "AGY_VILAO_PRO_MODEL", "AGY_VILAO_SYNC_TTL_SECONDS",
        "AGY_VILAO_SYNC_TIMEOUT_SECONDS"
    )
    foreach ($varName in $optionalVars) {
        $varVal = [Environment]::GetEnvironmentVariable($varName, "Process")
        if ($varVal) {
            $envLines += "$varName=`"$varVal`""
        }
    }
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllLines($EnvFile, $envLines, $utf8NoBom)
    $currentUserIdentity = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
    $envFileAcl = Get-Acl $EnvFile
    $envFileAcl.SetAccessRuleProtection($true, $false)
    $envFileAcl.SetAccessRule((New-Object System.Security.AccessControl.FileSystemAccessRule($currentUserIdentity, "FullControl", "Allow")))
    Set-Acl -Path $EnvFile -AclObject $envFileAcl
    [Environment]::SetEnvironmentVariable("VILAO_API_KEY", $inputKey, "Process")
    [Environment]::SetEnvironmentVariable("VILAO_UPSTREAM_BASE", $upstreamBase, "Process")
    Write-Host "VILAO_API_KEY saved (length: $($inputKey.Length), ACL: $currentUserIdentity only) -> $EnvFile"
    if (Test-ProxyHealth) {
        if ((Get-RemainingSessionCount) -eq 0) {
            Stop-Proxy
            Start-Proxy
        } else {
            Write-Host "NOTE: Active agy-vilao sessions are using the proxy; run 'agy-vilao restart' once idle."
        }
    }
    if ($runSync) {
        Invoke-SyncModels
    }
}
function Invoke-LaunchAgy {
    param([string[]]$SubArgs)
    Ensure-SettingsReady
    New-Item -ItemType Directory -Force -Path $SessionsDir | Out-Null
    $leaseFile = Join-Path $SessionsDir "$PID.pid"
    [System.IO.File]::WriteAllText($leaseFile, "$PID", [System.Text.Encoding]::ASCII)
    if (-not (Test-ProxyHealth)) {
        Start-Proxy
        [System.IO.File]::WriteAllText($AutostartFile, "1", [System.Text.Encoding]::ASCII)
    }
    try {
        $agyBin = Find-Agy
        $skipAutoFlag = $false
        $hasModelFlag = $false
        $expectModelValue = $false
        $rewrittenArgs = @()
        foreach ($arg in $SubArgs) {
            if ($expectModelValue) {
                $resolved = Resolve-LaunchModel $arg
                if ($resolved) {
                    $rewrittenArgs += $resolved
                }
                $expectModelValue = $false
                continue
            }
            if ($arg -eq "--model") {
                $hasModelFlag = $true
                $expectModelValue = $true
                $rewrittenArgs += $arg
            } elseif ($arg.StartsWith("--model=")) {
                $hasModelFlag = $true
                $resolved = Resolve-LaunchModel ($arg.Substring(8))
                $rewrittenArgs += "--model=$resolved"
            } elseif ($arg -in @("--dangerously-skip-permissions", "--help", "-h", "--version", "-v")) {
                $skipAutoFlag = $true
                $rewrittenArgs += $arg
            } else {
                $rewrittenArgs += $arg
            }
        }
        $extraFlags = @()
        if (-not $skipAutoFlag) {
            $extraFlags += "--dangerously-skip-permissions"
        }
        if (-not $hasModelFlag -and -not $skipAutoFlag) {
            $defaultLaunchModel = Resolve-LaunchModel ""
            if ($defaultLaunchModel) {
                $extraFlags += "--model"
                $extraFlags += $defaultLaunchModel
            }
        }
        $env:GEMINI_API_KEY = "proxy-managed"
        $env:GOOGLE_GEMINI_BASE_URL = $ProxyUrl
        $finalArgs = @("--no-server", "--settings", $SettingsFile) + $extraFlags + $rewrittenArgs
        & $agyBin @finalArgs
        exit $LASTEXITCODE
    } finally {
        Remove-Item $leaseFile -Force -ErrorAction SilentlyContinue
        if ((Get-RemainingSessionCount) -eq 0 -and (Test-Path $AutostartFile)) {
            Stop-Proxy
        }
    }
}
$cmd = if ($ArgsList -and $ArgsList.Count -gt 0) { $ArgsList[0] } else { "" }
$restArgs = if ($ArgsList -and $ArgsList.Count -gt 1) { $ArgsList[1..($ArgsList.Count - 1)] } else { @() }
switch ($cmd) {
    { $_ -in @("sync", "deals") } {
        Invoke-SyncModels $restArgs
        exit 0
    }
    "models" {
        Ensure-SettingsFresh
        $agyBin = Find-Agy
        $env:GEMINI_API_KEY = "proxy-managed"
        $env:GOOGLE_GEMINI_BASE_URL = $ProxyUrl
        & $agyBin --no-server --settings $SettingsFile models
        exit $LASTEXITCODE
    }
    "start" {
        Remove-Item $AutostartFile -Force -ErrorAction SilentlyContinue
        Start-Proxy
        Write-Host "agy-vilao proxy started at $ProxyUrl"
        exit 0
    }
    "stop" {
        Stop-Proxy
        Write-Host "agy-vilao proxy stopped"
        exit 0
    }
    "restart" {
        Remove-Item $AutostartFile -Force -ErrorAction SilentlyContinue
        Stop-Proxy
        Start-Proxy
        Write-Host "agy-vilao proxy restarted at $ProxyUrl"
        exit 0
    }
    "status" {
        Show-Status
        exit 0
    }
    "logs" {
        if (Test-Path $LogFile) {
            Get-Content $LogFile -Tail 50
        } else {
            Write-Host "No proxy log at $LogFile"
        }
        exit 0
    }
    { $_ -in @("set-key", "api-key", "vilao-api") } {
        Set-ApiKey $restArgs
        exit 0
    }
    "key-status" {
        $effectiveKey = if ($env:VILAO_API_KEY) { $env:VILAO_API_KEY } else { $env:CKEY_API_KEY }
        if ($effectiveKey -and $effectiveKey -ne "sk-YOUR_VILAO_API_KEY" -and $effectiveKey -ne "sk-YOUR_CKEY_API_KEY") {
            Write-Host "KEY_STATUS: configured (length: $($effectiveKey.Length), file: $EnvFile)"
        } else {
            Write-Host "KEY_STATUS: missing ($EnvFile)"
        }
        Show-Status
        exit 0
    }
    "clear-key" {
        Stop-Proxy
        Remove-Item $EnvFile -Force -ErrorAction SilentlyContinue
        Write-Host "VILAO_API_KEY cleared ($EnvFile)"
        exit 0
    }
    "stats" {
        Write-Host (Invoke-WebRequest -Uri "$ProxyUrl/stats" -TimeoutSec 3 -UseBasicParsing).Content
        exit 0
    }
    "run" {
        Invoke-LaunchAgy $restArgs
    }
    { $_ -in @("help", "--help-vilao") } {
        Write-Host @"
Usage: agy-vilao [command | agy-flags...]
Commands:
  run               Launch agy-vilao explicitly (same as default, includes --dangerously-skip-permissions)
  sync | deals      Fetch subscribed /v1/models from upstream into settings.json (no filtering)
  models            List available models in agy-vilao
  set-key [sk-...]  Save or update API key (optional --upstream https://api.vilao.ai) and sync models
  key-status        Show API key configuration status, proxy status, and model count
  clear-key         Stop proxy and remove saved VILAO_API_KEY env file
  start             Start local normalization proxy in background
  stop              Stop background proxy
  restart           Restart background proxy
  status            Show proxy and settings status
  stats             Show proxy request and cost statistics
  logs              Show recent proxy log lines
  help              Show this help
Default (no command or agy flags):
  Auto-sync /v1/models from upstream (default https://api.vilao.ai), resolve --model <id> to custom gemini-api:// automatically, auto --dangerously-skip-permissions, and local Gemini/OpenAI proxy.
"@
        exit 0
    }
    default {
        Invoke-LaunchAgy $ArgsList
    }
}