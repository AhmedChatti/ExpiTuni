# Run Flutter commands with SDK paths configured for this machine.
$env:Path = @(
    "C:\Users\yassi\flutter\bin",
    "$env:LOCALAPPDATA\Pub\Cache\bin",
    "$env:APPDATA\npm",
    "C:\Windows\System32\WindowsPowerShell\v1.0",
    "C:\Windows\System32"
) -join ";"

Set-Location $PSScriptRoot\..

if ($args.Count -eq 0) {
    Write-Host "Usage: .\scripts\run.ps1 [flutter args...]" -ForegroundColor Yellow
    Write-Host "Example: .\scripts\run.ps1 run" -ForegroundColor Yellow
    exit 1
}

& flutter @args
