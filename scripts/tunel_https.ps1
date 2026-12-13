# ES Stock · expõe a API que corre neste computador em HTTPS, com um túnel Cloudflare (sem conta).
# Útil quando o telemóvel não está na mesma rede, ou para a apresentação.
#   powershell -ExecutionPolicy Bypass -File .\scripts\tunel_https.ps1
$ErrorActionPreference = 'Stop'

if (-not (Get-Command cloudflared -ErrorAction SilentlyContinue)) {
  Write-Host "O cloudflared nao esta instalado. Instala com:" -ForegroundColor Yellow
  Write-Host "  winget install --id Cloudflare.cloudflared"
  Write-Host "Depois fecha e abre o PowerShell e corre este script outra vez."
  exit 1
}

try {
  $r = Invoke-WebRequest -UseBasicParsing -Uri 'http://localhost:3000/saude' -TimeoutSec 5
  Write-Host "API local a responder: $($r.Content)" -ForegroundColor Green
} catch {
  Write-Host "A API nao responde em localhost:3000. Abre outro terminal em 'server' e corre: npm start" -ForegroundColor Yellow
  exit 1
}

Write-Host "`nA abrir o tunel. Procura abaixo a linha https://....trycloudflare.com" -ForegroundColor Cyan
Write-Host "Na app, no ecra de login, toca em 'Servidor' e escreve esse endereco (com https://)."
Write-Host "O endereco muda sempre que o tunel e reiniciado. Ctrl+C para fechar.`n"
cloudflared tunnel --url http://localhost:3000
