# Adds Dart pub global bin to PATH for this session, then runs flutterfire.
$env:Path = "$env:LOCALAPPDATA\Pub\Cache\bin;C:\Users\yassi\flutter\bin;$env:APPDATA\npm;" + $env:Path
Set-Location $PSScriptRoot\..

Write-Host "Running flutterfire configure for expituni (Android)..." -ForegroundColor Cyan
flutterfire configure --project=expituni --platforms=android --yes --overwrite-firebase-options
