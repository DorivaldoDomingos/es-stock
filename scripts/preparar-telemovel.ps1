# ES Stock · prepara o projeto para correr no telemovel Android.
# Corre na pasta que contem "app" e "server":
#   powershell -ExecutionPolicy Bypass -File .\scripts\preparar-telemovel.ps1
$ErrorActionPreference = 'Stop'
$raiz = Get-Location

Write-Host "`n[1/4] AndroidManifest.xml" -ForegroundColor Cyan
$manifest = Join-Path $raiz 'app\android\app\src\main\AndroidManifest.xml'
if (-not (Test-Path $manifest)) {
  Write-Host "Nao encontrei $manifest" -ForegroundColor Red
  Write-Host "Abre o PowerShell na pasta que contem 'app' e 'server' e volta a correr o script."
  exit 1
}
$x = [IO.File]::ReadAllText($manifest)
$alterou = $false
if ($x -notmatch 'usesCleartextTraffic') {
  $x = ([regex]'<application').Replace($x, '<application android:usesCleartextTraffic="true"', 1)
  $alterou = $true
}
$perm = ''
if ($x -notmatch 'android.permission.INTERNET') { $perm += '    <uses-permission android:name="android.permission.INTERNET"/>' + "`r`n" }
if ($x -notmatch 'android.permission.CAMERA')   { $perm += '    <uses-permission android:name="android.permission.CAMERA"/>' + "`r`n" }
if ($perm -ne '') {
  $x = ([regex]'<application').Replace($x, ($perm + '    <application'), 1)
  $alterou = $true
}
if ($alterou) {
  [IO.File]::WriteAllText($manifest, $x, (New-Object Text.UTF8Encoding $false))
  Write-Host "Manifesto atualizado (internet, camara e http permitidos)." -ForegroundColor Green
} else {
  Write-Host "O manifesto ja estava correto." -ForegroundColor Green
}

Write-Host "`n[1b] Notificacoes (Gradle e permissao)" -ForegroundColor Cyan
if (Get-Command dart -ErrorAction SilentlyContinue) {
  Push-Location (Join-Path $raiz 'app')
  dart run tool/configurar_android.dart
  Pop-Location
} else {
  Write-Host "O comando dart nao foi encontrado. Na pasta app corre: dart run tool/configurar_android.dart" -ForegroundColor Yellow
}

Write-Host "`n[2/4] Base de dados (server\.env)" -ForegroundColor Cyan
$env = Join-Path $raiz 'server\.env'
if (Test-Path $env) {
  Get-Content $env | Where-Object { $_ -match '^(DB_HOST|DB_PORT|DB_USER|DB_NAME|PORT)=' } | ForEach-Object { Write-Host "  $_" }
  Write-Host "  (DB_PORT tem de ser a porta do MySQL no MAMP: 8889 por omissao, ou 3306)"
} else {
  Write-Host "Nao existe server\.env. Copia server\.env.example para server\.env e preenche-o." -ForegroundColor Yellow
}

Write-Host "`n[3/4] Endereco do PC (para escrever na app)" -ForegroundColor Cyan
$ips = Get-NetIPAddress -AddressFamily IPv4 |
  Where-Object { $_.IPAddress -notlike '127.*' -and $_.IPAddress -notlike '169.254.*' -and $_.InterfaceAlias -notmatch 'vEthernet|Bluetooth|Loopback|WSL' }
foreach ($i in $ips) { Write-Host ("  http://{0}:3000   ({1})" -f $i.IPAddress, $i.InterfaceAlias) -ForegroundColor Green }
Write-Host "  Usa o do Wi-Fi ou do hotspot. O IP muda se mudares de rede."

Write-Host "`n[4/4] O servidor esta a correr?" -ForegroundColor Cyan
try {
  $r = Invoke-WebRequest -UseBasicParsing -Uri 'http://localhost:3000/saude' -TimeoutSec 5
  Write-Host "Sim: $($r.Content)" -ForegroundColor Green
} catch {
  Write-Host "Nao responde. Abre outro terminal em 'server' e corre: npm start" -ForegroundColor Yellow
  Write-Host "Se der erro de base de dados, confirma o MAMP (Start Servers) e a DB_PORT acima."
}

Write-Host "`nSeguinte: na pasta 'app', fecha o flutter (q) e corre: flutter run" -ForegroundColor Cyan
Write-Host "No ecra de login, escreve o endereco do passo 3 e entra com dorivaldo.domingos@electrosmart.pt / EsStock2026!"
