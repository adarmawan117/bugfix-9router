@echo off
setlocal

set "NODE_EXE="
for /f "delims=" %%N in ('where node 2^>nul') do if not defined NODE_EXE set "NODE_EXE=%%N"
if not defined NODE_EXE if exist "%ProgramFiles%\FlyEnv-Data\env\node\node.exe" set "NODE_EXE=%ProgramFiles%\FlyEnv-Data\env\node\node.exe"
if not defined NODE_EXE if exist "%ProgramFiles%\nodejs\node.exe" set "NODE_EXE=%ProgramFiles%\nodejs\node.exe"
if not defined NODE_EXE goto :missing_node

for %%I in ("%NODE_EXE%") do set "PATH=%%~dpI;%PATH%"

set "CHUNKS_DIR="
for /f "delims=" %%R in ('call npm root -g 2^>nul') do if not defined CHUNKS_DIR if exist "%%R\9router\app\.next-cli-build\server\chunks" set "CHUNKS_DIR=%%R\9router\app\.next-cli-build\server\chunks"
if not defined CHUNKS_DIR if exist "%ProgramFiles%\FlyEnv-Data\env\node\node_modules\9router\app\.next-cli-build\server\chunks" set "CHUNKS_DIR=%ProgramFiles%\FlyEnv-Data\env\node\node_modules\9router\app\.next-cli-build\server\chunks"
if not defined CHUNKS_DIR if exist "%APPDATA%\npm\node_modules\9router\app\.next-cli-build\server\chunks" set "CHUNKS_DIR=%APPDATA%\npm\node_modules\9router\app\.next-cli-build\server\chunks"
if not defined CHUNKS_DIR if exist "%LOCALAPPDATA%\Programs\nodejs\node_modules\9router\app\.next-cli-build\server\chunks" set "CHUNKS_DIR=%LOCALAPPDATA%\Programs\nodejs\node_modules\9router\app\.next-cli-build\server\chunks"

echo ==================================================
echo  9Router Patch: Antigravity Thought Signature Fix
echo ==================================================
echo.

if not defined CHUNKS_DIR goto :missing_target
if not exist "%CHUNKS_DIR%" goto :missing_target
echo [OK] Target chunks ditemukan: %CHUNKS_DIR%

"%NODE_EXE%" "%~dp0thought-signature-tool.js" patch "%CHUNKS_DIR%"
if errorlevel 1 goto :patch_err

echo.
echo [SUKSES] Patch Antigravity Thought Signature aktif ^& lolos verifikasi sintaks.
echo PENTING: Restart 9Router agar perubahan langsung berlaku.
echo.
if not "%~1"=="--nopause" pause
exit /b 0

:missing_node
echo [ERROR] Node.js tidak ditemukan di PATH maupun lokasi standar Windows.
if not "%~1"=="--nopause" pause
exit /b 1

:missing_target
echo [ERROR] Folder server\chunks milik 9router tidak ditemukan otomatis.
echo Pastikan 9router sudah terpasang secara global via npm.
if not "%~1"=="--nopause" pause
exit /b 1

:patch_err
echo [ERROR] Patch gagal diterapkan! Jalankan sebagai Administrator jika perlu.
if not "%~1"=="--nopause" pause
exit /b 1
