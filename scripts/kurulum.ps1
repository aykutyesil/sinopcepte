# SinopCepte tek seferlik kurulum (Docker YOK). Proje kökünde çalıştır:
#   powershell -ExecutionPolicy Bypass -File scripts\kurulum.ps1
# Veritabanını sıfırdan yeniden yüklemek için sonuna -Sifirla ekle (yereldeki tüm veriyi siler).
param([switch]$Sifirla)
$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent
Set-Location $root
function Adim($m) { Write-Host "`n==> $m" -ForegroundColor Cyan }
function Hata($m) { Write-Host "HATA: $m" -ForegroundColor Red; exit 1 }

Adim "Programlar kontrol ediliyor"
$java = (& java -version 2>&1 | Out-String)
if ($java -notmatch 'version "(17|21)') { Hata "Java 17 gerekli. Kur: winget install EclipseAdoptium.Temurin.17.JDK" }
try { $node = (& node -v) } catch { Hata "Node.js 24 gerekli. Kur: winget install OpenJS.NodeJS" }
if ([int]($node.TrimStart('v').Split('.')[0]) -lt 22) { Hata "Node.js $node eski; 24 kur: winget install OpenJS.NodeJS" }
$pgBin = Get-ChildItem "C:\Program Files\PostgreSQL\*\bin\psql.exe" -ErrorAction SilentlyContinue | Sort-Object FullName -Descending | Select-Object -First 1
if (-not $pgBin) {
  # PostgreSQL yok: rastgele yönetici şifresiyle sessiz kur, şifreyi yalnız yereldeki .env'ye yaz (git'e girmez).
  Write-Host "PostgreSQL bulunamadı, kuruluyor (Windows onay penceresine Evet de)..."
  $script:pgSuper = [guid]::NewGuid().ToString('N')
  winget install -e --id PostgreSQL.PostgreSQL.17 --silent --accept-source-agreements --accept-package-agreements --override "--mode unattended --unattendedmodeui none --superpassword $script:pgSuper --serverport 5432"
  $pgBin = Get-ChildItem "C:\Program Files\PostgreSQL\*\bin\psql.exe" -ErrorAction SilentlyContinue | Sort-Object FullName -Descending | Select-Object -First 1
  if (-not $pgBin) { Hata "PostgreSQL kurulamadı. Elle kur: winget install PostgreSQL.PostgreSQL.17" }
}
$psql = $pgBin.FullName
Write-Host "Java, Node $node, $psql tamam"

Adim ".env dosyası"
if (-not (Test-Path .env)) {
  Copy-Item .env.example .env
  (Get-Content .env) -replace '^DB_USERNAME=.*','DB_USERNAME=sinopcepte' -replace '^DB_PASSWORD=.*','DB_PASSWORD=sinopcepte' -replace '^ADMIN_USERNAME=.*','ADMIN_USERNAME=admin' -replace '^ADMIN_PASSWORD=.*',("ADMIN_PASSWORD=" + [guid]::NewGuid().ToString('N')) -replace '^SESSION_COOKIE_SECURE=.*','SESSION_COOKIE_SECURE=false' | Set-Content .env -Encoding utf8
  Write-Host ".env oluşturuldu"
} else { Write-Host ".env zaten var, dokunulmadı" }
if ($script:pgSuper) { Add-Content .env "`n# Kurulum betiğinin kurduğu PostgreSQL'in yönetici şifresi (yalnız bu bilgisayarda)`nPG_SUPER_PASSWORD=$script:pgSuper" }
$envs = @{}; Get-Content .env | Where-Object { $_ -match '^\s*([A-Z_]+)=(.*)$' } | ForEach-Object { $envs[$Matches[1]] = $Matches[2].Trim() }
$dbUser = $envs['DB_USERNAME']; $dbPass = $envs['DB_PASSWORD']

Adim "Veritabanı kullanıcısı ve veritabanı (postgres yönetici şifresi sorulabilir)"
if (-not $env:PGPASSWORD_POSTGRES -and $envs['PG_SUPER_PASSWORD']) { $env:PGPASSWORD_POSTGRES = $envs['PG_SUPER_PASSWORD'] }
if (-not $env:PGPASSWORD_POSTGRES) { $sec = Read-Host "postgres kullanıcısının şifresi (PostgreSQL kurarken verdiğin)" -AsSecureString; $env:PGPASSWORD_POSTGRES = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec)) }
$env:PGPASSWORD = $env:PGPASSWORD_POSTGRES
$sql = @"
DO `$`$BEGIN IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname='$dbUser') THEN CREATE ROLE "$dbUser" LOGIN PASSWORD '$dbPass'; ELSE ALTER ROLE "$dbUser" PASSWORD '$dbPass'; END IF; END`$`$;
"@
& $psql -h localhost -p 5432 -U postgres -d postgres -v ON_ERROR_STOP=1 -qc $sql; if ($LASTEXITCODE) { Hata "postgres'e bağlanılamadı. PostgreSQL servisi çalışıyor mu, şifre doğru mu?" }
$exists = & $psql -h localhost -p 5432 -U postgres -d postgres -Atc "SELECT 1 FROM pg_database WHERE datname='sinopcepte'"
if ($exists -and $Sifirla) { & $psql -h localhost -p 5432 -U postgres -d postgres -qc "DROP DATABASE sinopcepte WITH (FORCE)"; $exists = $null }
if (-not $exists) { & $psql -h localhost -p 5432 -U postgres -d postgres -qc "CREATE DATABASE sinopcepte OWNER `"$dbUser`" ENCODING 'UTF8' TEMPLATE template0"; Write-Host "sinopcepte veritabanı açıldı" }

Adim "Örnek veriler (scripts\db\sinopcepte.sql)"
$env:PGPASSWORD = $dbPass
$tables = & $psql -h localhost -p 5432 -U $dbUser -d sinopcepte -Atc "SELECT count(*) FROM information_schema.tables WHERE table_schema='public'"
if ([int]$tables -gt 0) {
  Write-Host "Veritabanında zaten tablo var, yükleme atlandı. Sıfırdan yüklemek için: scripts\kurulum.ps1 -Sifirla"
} else {
  & $psql -h localhost -p 5432 -U $dbUser -d sinopcepte -v ON_ERROR_STOP=1 -q -f scripts\db\sinopcepte.sql | Out-Null
  if ($LASTEXITCODE) { Hata "Veri yüklenemedi (yukarıdaki hataya bak)" }
  Write-Host "Veriler yüklendi"
}

Adim "Frontend paketleri (npm install)"
Push-Location frontend; npm install --no-audit --no-fund; if ($LASTEXITCODE) { Pop-Location; Hata "npm install başarısız" }; Pop-Location

Write-Host "`nKURULUM TAMAM. Başlatmak için: powershell -ExecutionPolicy Bypass -File scripts\baslat.ps1" -ForegroundColor Green
