# Backend (8080) ve siteyi (3000) iki ayrı pencerede açar. Proje kökünde:
#   powershell -ExecutionPolicy Bypass -File scripts\baslat.ps1
$root = Split-Path $PSScriptRoot -Parent
$back = @"
Set-Location '$root\backend'
Get-Content '$root\.env' | Where-Object { `$_ -match '^\s*([A-Z_]+)=(.*)$' } | ForEach-Object { Set-Item "env:`$(`$Matches[1])" `$Matches[2].Trim() }
Remove-Item env:DB_PORT -ErrorAction SilentlyContinue
.\mvnw.cmd spring-boot:run "-Dspring-boot.run.jvmArguments=-Duser.timezone=Europe/Istanbul"
"@
Start-Process powershell -ArgumentList "-NoExit", "-Command", $back
Start-Process powershell -ArgumentList "-NoExit", "-Command", "Set-Location '$root\frontend'; npm run dev"
Write-Host "Backend ve site ayrı pencerelerde açılıyor. Backend hazır olunca (Started ... yazısı) http://localhost:3000 adresine git."
