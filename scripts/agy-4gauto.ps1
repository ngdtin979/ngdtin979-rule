param(
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$ArgsList
)

$ErrorActionPreference = "Stop"

$ConfigDir = Join-Path $env:USERPROFILE ".config\agy-4gauto-proxy"
$ShareDir = Join-Path $env:USERPROFILE ".local\share\agy-4gauto-proxy"
$EnvFile = Join-Path $ConfigDir "env"
$SettingsFile = Join-Path $ConfigDir "settings.json"
$FillerScript = Join-Path $ShareDir "fourgauto_models_filler.py"
$ProxyScript = Join-Path $ShareDir "agy_4gauto_proxy.py"

function Find-Python {
    $candidates = @(
        (Get-Command python -ErrorAction SilentlyContinue | Where-Object { $_.Source -notmatch "WindowsApps" } | Select-Object -First 1 -ExpandProperty Source),
        (Get-ChildItem "$env:LocalAppData\Programs\Python\Python3*\python.exe" -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName),
        "C:\Program Files\Python312\python.exe",
        "C:\Program Files\Python311\python.exe"
    )
    foreach ($c in $candidates) {
        if ($c -and (Test-Path $c)) { return $c }
    }
    throw "ERROR: Python 3 not found. Install Python 3 and retry."
}

function Find-Agy {
    if ($env:AGY_BIN -and (Test-Path $env:AGY_BIN)) { return $env:AGY_BIN }
    $cmd = Get-Command agy -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty Source
    if ($cmd) { return $cmd }
    $fallback = Join-Path $env:LocalAppData "agy\bin\agy.exe"
    if (Test-Path $fallback) { return $fallback }
    throw "ERROR: agy.exe not found in PATH or $fallback"
}

function Load-EnvFile {
    if (Test-Path $EnvFile) {
        Get-Content $EnvFile | ForEach-Object {
            if ($_ -match '^\s*([A-Za-z_][A-Za-z0-9_]*)=(.*)$') {
                $k = $matches[1]
                $v = $matches[2].Trim().Trim('"').Trim("'")
                if (-not [Environment]::GetEnvironmentVariable($k, "Process")) {
                    [Environment]::SetEnvironmentVariable($k, $v, "Process")
                }
            }
        }
    }
}

Load-EnvFile

$ProxyHost = if ($env:AGY_CKEY_PROXY_HOST) { $env:AGY_CKEY_PROXY_HOST } else { "127.0.0.1" }
$ProxyPort = if ($env:AGY_CKEY_PROXY_PORT) { $env:AGY_CKEY_PROXY_PORT } else { "18789" }
$ProxyUrl = "http://${ProxyHost}:${ProxyPort}"
$PidFile = if ($ProxyPort -eq "18789") { Join-Path $ConfigDir "proxy.pid" } else { Join-Path $ConfigDir "proxy-${ProxyPort}.pid" }
$LogFile = if ($ProxyPort -eq "18789") { Join-Path $ConfigDir "proxy.log" } else { Join-Path $ConfigDir "proxy-${ProxyPort}.log" }

function Test-ProxyHealth {
    try {
        $resp = Invoke-WebRequest -Uri "$ProxyUrl/health" -TimeoutSec 2 -UseBasicParsing -ErrorAction Stop
        return $resp.StatusCode -eq 200
    } catch {
        return $false
    }
}

function Start-Proxy {
    if (Test-ProxyHealth) {
        Write-Host "Proxy already running at $ProxyUrl"
        return
    }
    New-Item -ItemType Directory -Force -Path $ConfigDir | Out-Null
    $py = Find-Python
    $proc = Start-Process -FilePath $py -ArgumentList @($ProxyScript) -RedirectStandardOutput $LogFile -RedirectStandardError "$LogFile.err" -WindowStyle Hidden -PassThru
    Set-Content -Path $PidFile -Value $proc.Id -Encoding ASCII
    for ($i = 0; $i -lt 20; $i++) {
        Start-Sleep -Milliseconds 250
        if (Test-ProxyHealth) {
            Write-Host "Proxy started at $ProxyUrl (PID $($proc.Id))"
            return
        }
    }
    throw "ERROR: Proxy failed to start. Check $LogFile and $LogFile.err"
}

function Stop-Proxy {
    if (Test-Path $PidFile) {
        $pidVal = (Get-Content $PidFile -ErrorAction SilentlyContinue | Select-Object -First 1).Trim()
        if ($pidVal -match '^\d+$') {
            Stop-Process -Id ([int]$pidVal) -Force -ErrorAction SilentlyContinue
        }
        Remove-Item $PidFile -Force -ErrorAction SilentlyContinue
    }
    Write-Host "Proxy stopped."
}

$cmdName = if ($ArgsList -and $ArgsList.Count -gt 0) { $ArgsList[0] } else { "" }

switch ($cmdName) {
    "help" {
        Write-Host @"
agy-4gauto (Windows PowerShell wrapper)
Usage:
  agy-4gauto [agy args...]         Start proxy (if needed) and launch agy
  agy-4gauto set-key [--upstream U] Save CKEY_API_KEY to $EnvFile
  agy-4gauto key-status            Show API key and upstream status
  agy-4gauto clear-key             Remove saved API key
  agy-4gauto sync                  Sync /v1/models into settings.json
  agy-4gauto models                List synced models
  agy-4gauto start|stop|status     Manage local proxy ($ProxyUrl)
  agy-4gauto stats                 Show proxy /stats
"@
        exit 0
    }
    "key-status" {
        $hasKey = [bool]$env:CKEY_API_KEY
        $upstream = if ($env:CKEY_UPSTREAM_BASE) { $env:CKEY_UPSTREAM_BASE } else { "https://4gauto.fun" }
        Write-Host "Key configured: $hasKey"
        Write-Host "Upstream: $upstream"
        Write-Host "Env file: $EnvFile"
        exit 0
    }
    "clear-key" {
        if (Test-Path $EnvFile) { Remove-Item $EnvFile -Force }
        Write-Host "Removed $EnvFile"
        exit 0
    }
    "set-key" {
        $upstream = if ($env:CKEY_UPSTREAM_BASE) { $env:CKEY_UPSTREAM_BASE } else { "https://4gauto.fun" }
        $noSync = $false
        for ($i = 1; $i -lt $ArgsList.Count; $i++) {
            if ($ArgsList[$i] -eq "--upstream" -and ($i + 1) -lt $ArgsList.Count) {
                $upstream = $ArgsList[$i + 1]; $i++
            } elseif ($ArgsList[$i] -eq "--no-sync") {
                $noSync = $true
            }
        }
        $key = $null
        if ([Console]::IsInputRedirected) {
            $key = ([Console]::In.ReadToEnd()).Trim()
        } else {
            $sec = Read-Host "Enter CKEY_API_KEY (sk-...)" -AsSecureString
            $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec)
            $key = [Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr).Trim()
        }
        if (-not $key) { throw "ERROR: Empty API key." }
        New-Item -ItemType Directory -Force -Path $ConfigDir | Out-Null
        @(
            "CKEY_API_KEY=`"$key`""
            "CKEY_UPSTREAM_BASE=`"$upstream`""
            "AGY_CKEY_PROXY_HOST=`"$ProxyHost`""
            "AGY_CKEY_PROXY_PORT=`"$ProxyPort`""
        ) | Set-Content -Path $EnvFile -Encoding UTF8
        [Environment]::SetEnvironmentVariable("CKEY_API_KEY", $key, "Process")
        [Environment]::SetEnvironmentVariable("CKEY_UPSTREAM_BASE", $upstream, "Process")
        Write-Host "Saved API key to $EnvFile"
        if (-not $noSync) {
            $py = Find-Python
            & $py $FillerScript
        }
        exit 0
    }
    "sync" {
        $py = Find-Python
        & $py $FillerScript
        exit $LASTEXITCODE
    }
    "models" {
        if (-not (Test-Path $SettingsFile)) { throw "ERROR: $SettingsFile not found. Run 'agy-4gauto sync' first." }
        $json = Get-Content $SettingsFile -Raw | ConvertFrom-Json
        $json.customModelsConfig.models | ForEach-Object { $_.label }
        exit 0
    }
    "start" {
        Start-Proxy
        exit 0
    }
    "stop" {
        Stop-Proxy
        exit 0
    }
    "status" {
        if (Test-ProxyHealth) {
            Write-Host "Proxy is RUNNING at $ProxyUrl"
        } else {
            Write-Host "Proxy is STOPPED"
        }
        exit 0
    }
    "stats" {
        Invoke-RestMethod -Uri "$ProxyUrl/stats" -TimeoutSec 3 | ConvertTo-Json -Depth 5
        exit 0
    }
    default {
        Start-Proxy
        $agy = Find-Agy
        $passArgs = @("--settings", $SettingsFile)
        if ($ArgsList -notcontains "--no-skip-permissions" -and $ArgsList -notcontains "--dangerously-skip-permissions") {
            $passArgs += "--dangerously-skip-permissions"
        }
        $filtered = @()
        for ($i = 0; $i -lt $ArgsList.Count; $i++) {
            if ($ArgsList[$i] -eq "--no-skip-permissions") { continue }
            if ($ArgsList[$i] -eq "--model" -and ($i + 1) -lt $ArgsList.Count) {
                $m = $ArgsList[$i + 1]
                if ($m -notmatch '://') { $m = "gemini-api://$m" }
                $filtered += "--model"
                $filtered += $m
                $i++
            } else {
                $filtered += $ArgsList[$i]
            }
        }
        $env:GEMINI_API_KEY = "sk-proxy-local"
        $env:GOOGLE_GEMINI_BASE_URL = $ProxyUrl
        & $agy @passArgs @filtered
        exit $LASTEXITCODE
    }
}
