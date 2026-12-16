@echo off
setlocal

set "NODE_EXE="
for /f "delims=" %%N in ('where node 2^>nul') do if not defined NODE_EXE set "NODE_EXE=%%N"
if not defined NODE_EXE if exist "%ProgramFiles%\FlyEnv-Data\env\node\node.exe" set "NODE_EXE=%ProgramFiles%\FlyEnv-Data\env\node\node.exe"
if not defined NODE_EXE if exist "%ProgramFiles%\nodejs\node.exe" set "NODE_EXE=%ProgramFiles%\nodejs\node.exe"
if not defined NODE_EXE goto :missing_node

for %%I in ("%NODE_EXE%") do set "PATH=%%~dpI;%PATH%"

set "MITM_SERVER="
for /f "delims=" %%R in ('call npm root -g 2^>nul') do if not defined MITM_SERVER if exist "%%R\9router\app\src\mitm\server.js" set "MITM_SERVER=%%R\9router\app\src\mitm\server.js"
if not defined MITM_SERVER if exist "%ProgramFiles%\FlyEnv-Data\env\node\node_modules\9router\app\src\mitm\server.js" set "MITM_SERVER=%ProgramFiles%\FlyEnv-Data\env\node\node_modules\9router\app\src\mitm\server.js"
if not defined MITM_SERVER if exist "%APPDATA%\npm\node_modules\9router\app\src\mitm\server.js" set "MITM_SERVER=%APPDATA%\npm\node_modules\9router\app\src\mitm\server.js"
if not defined MITM_SERVER if exist "%LOCALAPPDATA%\Programs\nodejs\node_modules\9router\app\src\mitm\server.js" set "MITM_SERVER=%LOCALAPPDATA%\Programs\nodejs\node_modules\9router\app\src\mitm\server.js"

echo ==================================================
echo  9Router Patch: MITM Gzip Request Decompression
echo ==================================================
echo.

if not defined MITM_SERVER goto :missing_target
if not exist "%MITM_SERVER%" goto :missing_target
echo [OK] Target ditemukan: %MITM_SERVER%

"%NODE_EXE%" "%~dp0mitm-gzip-tool.js" patch "%MITM_SERVER%"
if errorlevel 1 goto :patch_err

echo.
echo [SUKSES] Patch MITM Gzip aktif dan lolos verifikasi sintaks.
echo PENTING: Restart MITM Proxy 9Router, lalu restart Antigravity IDE jika masih terbuka.
echo.
if not "%~1"=="--nopause" pause
exit /b 0

:missing_node
echo [ERROR] Node.js tidak ditemukan di PATH maupun lokasi standar Windows.
if not "%~1"=="--nopause" pause
exit /b 1

:missing_target
echo [ERROR] File app\src\mitm\server.js milik 9router tidak ditemukan otomatis.
echo Pastikan 9router sudah terpasang secara global via npm.
if not "%~1"=="--nopause" pause
exit /b 1

:patch_err
echo [ERROR] Patch gagal diterapkan! Jalankan sebagai Administrator jika perlu.
if not "%~1"=="--nopause" pause
exit /b 1
