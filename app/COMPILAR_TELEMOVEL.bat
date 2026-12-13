@echo off
REM ES Stock - compila e instala a app no telemovel Android (cabo USB, depuracao USB ativa).
REM Copia a app para C:\es\app porque o Windows nao aguenta caminhos com mais de 260 caracteres
REM (erro "impellerc failure: Could not write file ... stretch_effect.frag").
set DESTINO=C:\es\app

echo [1/5] A copiar a app para %DESTINO% ...
robocopy "%~dp0." "%DESTINO%" /E /XD build .dart_tool .idea /XF COMPILAR_TELEMOVEL.bat /NFL /NDL /NJH /NJS /NP >nul
if errorlevel 8 (
  echo ERRO a copiar os ficheiros.
  pause
  exit /b 1
)

cd /d "%DESTINO%"

echo [2/5] Android: a preparar a pasta android (so da 1.a vez) ...
if not exist android\app\src\main\AndroidManifest.xml (
  call flutter create --project-name es_stock --platforms=android .
)

echo [3/5] A obter as dependencias ...
call flutter pub get
if errorlevel 1 goto erro

echo [4/5] A configurar permissoes e notificacoes ...
call dart run tool\configurar_android.dart
if errorlevel 1 goto erro

echo [5/5] A instalar no telemovel ...
call flutter devices
call flutter run --release
if errorlevel 1 goto erro
goto fim

:erro
echo.
echo Algo falhou. Copie as linhas por baixo de "What went wrong" e envie ao grupo.
:fim
pause
