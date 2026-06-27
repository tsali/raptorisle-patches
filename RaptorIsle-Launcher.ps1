# Raptor Isle Launcher - syncs custom content from GitHub, sets realmlist, launches WoW
$ErrorActionPreference = "Stop"
$ManifestUrl = "https://raw.githubusercontent.com/tsali/raptorisle-patches/main/manifest.json"
$WowDir = $PSScriptRoot
$DataDir = Join-Path $WowDir "Data"
Write-Host "=== Raptor Isle ===" -ForegroundColor Magenta
try { $m = Invoke-RestMethod -Uri $ManifestUrl -TimeoutSec 20 }
catch { Write-Host "Patch server unreachable - launching with existing files." -ForegroundColor Yellow; $m = $null }
if ($m) {
  Get-ChildItem -Path $DataDir -Directory | Where-Object { $_.Name -match '^[a-zA-Z]{4}$' } | ForEach-Object {
    Set-Content -Path (Join-Path $_.FullName "realmlist.wtf") -Value $m.realmlist -Encoding ASCII
  }
  Write-Host "Realmlist set -> $($m.realmlist)" -ForegroundColor Green
  foreach ($p in $m.patches) {
    $dest = Join-Path $DataDir $p.file; $need = $true
    if (Test-Path $dest) { if ((Get-FileHash $dest -Algorithm MD5).Hash.ToLower() -eq $p.hash.ToLower()) { $need = $false } }
    if ($need) { Write-Host "Downloading $($p.file)..." -ForegroundColor Cyan; Invoke-WebRequest -Uri $p.url -OutFile $dest -TimeoutSec 1200; Write-Host "  done" -ForegroundColor Green }
    else { Write-Host "$($p.file) up to date" }
  }
}
Write-Host "Launching..." -ForegroundColor Magenta
Start-Process -FilePath (Join-Path $WowDir "Wow.exe")
