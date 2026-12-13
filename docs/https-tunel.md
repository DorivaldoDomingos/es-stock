# HTTPS e acesso fora da rede local

A API corre no computador do grupo (Node.js + MySQL). Para a demonstração isso chega, mas há dois limites: o telemóvel tem de estar na mesma rede e o tráfego vai em `http`, sem cifra. Um **túnel HTTPS** resolve os dois sem alojar a API em lado nenhum.

## Como usar (Windows)

1. Instalar uma vez: `winget install --id Cloudflare.cloudflared` (fechar e abrir o PowerShell).
2. Terminal 1, pasta `server`: `npm start`.
3. Terminal 2, pasta do projeto: `powershell -ExecutionPolicy Bypass -File .\scripts\tunel_https.ps1`.
4. O túnel escreve uma linha `https://qualquer-coisa.trycloudflare.com`. No ecrã de login da app, tocar em **Servidor** e escrever esse endereço.

O endereço muda sempre que o túnel é reiniciado, e só funciona enquanto o computador, a API e o túnel estiverem ligados. Não é um alojamento permanente.

## O que a API já faz para isto ser seguro

- Quando o pedido chega por HTTPS, a resposta traz `Strict-Transport-Security`.
- O IP do cliente é lido de `X-Forwarded-For` só se o pedido vier do próprio computador (o túnel), por isso não se pode falsificar para fugir ao limite de tentativas.
- Quatro cabeçalhos de segurança em todas as respostas (`X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy` e `Cache-Control: no-store`) e o `X-Powered-By` removido.
- Limite de tentativas de login: 10 falhas em 15 minutos para o mesmo email e IP (resposta `429`).
- Limite de contas novas: 30 por hora e por IP.
- Em produção (`NODE_ENV=production`) a API recusa arrancar sem `JWT_SECRET`.

## O que fica de fora

- A base de dados continua só no computador do grupo.
- Alojar a API num serviço online (Render, Railway, etc.) exigia MySQL alojado e dados migrados. Fica como trabalho futuro.
- Não foi testado o túnel neste ambiente de desenvolvimento: confirmar uma vez antes da apresentação (`/saude` pelo endereço https no browser do telemóvel).
