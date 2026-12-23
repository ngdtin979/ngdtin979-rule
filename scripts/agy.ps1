# AGY_PROVIDER_WRAPPER
param(
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$ArgsList
)
$ErrorActionPreference = "Stop"
$ShareDir = Join-Path $env:USERPROFILE ".local\share\agy-providers"
$CliScript = Join-Path $ShareDir "agy_cli.py"
if (-not (Test-Path $CliScript)) {
    $LocalCli = Join-Path $PSScriptRoot "agy_cli.py"
    if (Test-Path $LocalCli) {
        $CliScript = $LocalCli
    }
}
function Find-Python {
    if ($env:AGY_PYTHON_BIN -and (Test-Path $env:AGY_PYTHON_BIN)) {
        return $env:AGY_PYTHON_BIN
    }
    $candidates = @(
        (Get-Command python -ErrorAction SilentlyContinue | Where-Object { $_.Source -notmatch "WindowsApps" } | Select-Object -First 1 -ExpandProperty Source),
        (Get-ChildItem "$env:LocalAppData\Programs\Python\Python3*\python.exe" -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName),
        "C:\Program Files\Python313\python.exe",
        "C:\Program Files\Python312\python.exe",
        "C:\Program Files\Python311\python.exe"
    )
    foreach ($candidate in $candidates) {
        if ($candidate -and (Test-Path $candidate)) {
            return $candidate
        }
    }
    throw "ERROR: Python 3 not found. Install Python 3 or set AGY_PYTHON_BIN."
}
$pythonBin = Find-Python
& $pythonBin $CliScript @ArgsList
exit $LASTEXITCODE