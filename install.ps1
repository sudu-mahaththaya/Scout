$ErrorActionPreference = "Stop"
$repo = "sudu-mahaththaya/Scout"
$asset = "scout-windows-x64.exe"
$out = "$env:USERPROFILE\Downloads\scout.exe"
$url = "https://github.com/$repo/releases/latest/download/$asset"
Write-Host "Downloading Scout..."
Invoke-WebRequest -Uri $url -OutFile $out
Write-Host "Saved to $out"
Write-Host "Double-click the file to run it."
