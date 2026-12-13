# Arranque rapido (Windows + MAMP)

1. MAMP: Start (MySQL verde).
2. MySQL Workbench: executar database/create.sql e depois database/populate.sql.
3. Pasta server: copiar .env.example para .env  (copy .env.example .env)
4. Terminal 1 (pasta server):  npm install   (so da 1.a vez)  e depois  npm start
   -> "ES Stock API a correr em http://localhost:3000"
   Teste: http://localhost:3000/saude  ->  {"estado":"ok"}
5. App no telemovel Android (cabo USB, depuracao USB ativa): em app\ fazer duplo clique em
   COMPILAR_TELEMOVEL.bat. Copia a app para C:\es\app (evita o limite de 260 caracteres do Windows),
   gera a pasta android, configura permissoes e instala a app.
   No browser: na pasta app, flutter create --project-name es_stock .  ;  flutter pub get ;
   dart run tool/configurar_android.dart ;  flutter run -d chrome
   No login indicar o servidor: http://IP-do-PC:3000 (mesma Wi-Fi do PC).
6. Login: dorivaldo.domingos@electrosmart.pt / EsStock2026!

Porta 3000 ocupada (EADDRINUSE): netstat -ano | findstr :3000  e  taskkill /PID <numero> /F
Nao escrever os sinais < > nos comandos.
