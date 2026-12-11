@echo off
setlocal EnableExtensions
chcp 65001 >nul
title TradutorTempoReal - Compilacao do APK

set "PROJECT_DIR=%~dp0"
if exist "%PROJECT_DIR%settings.gradle.kts" goto PROJECT_FOUND

if exist "%PROJECT_DIR%TradutorTempoReal\settings.gradle.kts" (
  set "PROJECT_DIR=%PROJECT_DIR%TradutorTempoReal\"
  goto PROJECT_FOUND
)

if exist "%USERPROFILE%\Downloads\TradutorTempoReal\settings.gradle.kts" (
  set "PROJECT_DIR=%USERPROFILE%\Downloads\TradutorTempoReal\"
  goto PROJECT_FOUND
)

if exist "%USERPROFILE%\Desktop\TradutorTempoReal\settings.gradle.kts" (
  set "PROJECT_DIR=%USERPROFILE%\Desktop\TradutorTempoReal\"
  goto PROJECT_FOUND
)

echo.
echo ================================================================
echo  NAO FOI POSSIVEL LOCALIZAR A PASTA DO PROJETO
echo ================================================================
echo.
echo Arraste para esta janela a pasta TradutorTempoReal que contem
echo settings.gradle.kts e pressione ENTER.
set /p "PROJECT_DIR=Caminho da pasta do projeto: "
set "PROJECT_DIR=%PROJECT_DIR:"=%"
for %%I in ("%PROJECT_DIR%") do set "PROJECT_DIR=%%~fI\"
if not exist "%PROJECT_DIR%settings.gradle.kts" goto PROJECT_NOT_FOUND

:PROJECT_FOUND
if not exist "%PROJECT_DIR%compilar-apk.ps1" goto SCRIPT_NOT_FOUND
if not exist "%PROJECT_DIR%gradlew.bat" goto WRAPPER_NOT_FOUND

pushd "%PROJECT_DIR%"
echo.
echo ================================================================
echo  TRADUTORTEMPOREAL - COMPILACAO LIMPA DO APK
echo ================================================================
echo Pasta do projeto: %PROJECT_DIR%
echo.
echo O compilador sera executado agora. Se houver erro, o log ficara em:
echo %PROJECT_DIR%logs\
echo.

powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%PROJECT_DIR%compilar-apk.ps1" -SemPausa
set "BUILD_EXIT=%ERRORLEVEL%"

echo.
echo ================================================================
if "%BUILD_EXIT%"=="0" (
  echo RESULTADO: COMPILACAO CONCLUIDA.
  echo Confira o APK na pasta dist.
) else (
  echo RESULTADO: FALHA NA COMPILACAO. Codigo: %BUILD_EXIT%
  echo Abra o arquivo .log mais recente dentro da pasta logs.
)
echo.
echo ESTA JANELA FICARA ABERTA.
echo Digite EXIT e pressione ENTER para fechar.
echo ================================================================
echo.
%ComSpec% /k
popd
exit /b %BUILD_EXIT%

:PROJECT_NOT_FOUND
echo.
echo ERRO: a pasta informada nao contem settings.gradle.kts.
goto KEEP_OPEN

:SCRIPT_NOT_FOUND
echo.
echo ERRO: nao encontrei compilar-apk.ps1 dentro da pasta do projeto.
goto KEEP_OPEN

:WRAPPER_NOT_FOUND
echo.
echo ERRO: nao encontrei gradlew.bat dentro da pasta do projeto.
goto KEEP_OPEN

:KEEP_OPEN
set "BUILD_EXIT=2"
echo Confira o caminho e tente novamente.
echo A janela ficara aberta. Digite EXIT para fechar.
%ComSpec% /k
exit /b %BUILD_EXIT%
