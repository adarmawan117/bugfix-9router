@echo off
setlocal

set "NODE_EXE="
for /f "delims=" %%N in ('where node 2^>nul') do if not defined NODE_EXE set "NODE_EXE=%%N"
if not defined NODE_EXE if exist "%ProgramFiles%\FlyEnv-Data\env\node\node.exe" set "NODE_EXE=%ProgramFiles%\FlyEnv-Data\env\node\node.exe"
if not defined NODE_EXE if exist "%ProgramFiles%\nodejs\node.exe" set "NODE_EXE=%ProgramFiles%\nodejs\node.exe"
if not defined NODE_EXE goto :missing_node

for %%I in ("%NODE_EXE%") do set "PATH=%%~dpI;%PATH%"

set "CSS_DIR="
for /f "delims=" %%R in ('call npm root -g 2^>nul') do if not defined CSS_DIR if exist "%%R\9router\app\.next-cli-build\static\css" set "CSS_DIR=%%R\9router\app\.next-cli-build\static\css"
if not defined CSS_DIR if exist "%ProgramFiles%\FlyEnv-Data\env\node\node_modules\9router\app\.next-cli-build\static\css" set "CSS_DIR=%ProgramFiles%\FlyEnv-Data\env\node\node_modules\9router\app\.next-cli-build\static\css"
if not defined CSS_DIR if exist "%APPDATA%\npm\node_modules\9router\app\.next-cli-build\static\css" set "CSS_DIR=%APPDATA%\npm\node_modules\9router\app\.next-cli-build\static\css"
if not defined CSS_DIR if exist "%LOCALAPPDATA%\Programs\nodejs\node_modules\9router\app\.next-cli-build\static\css" set "CSS_DIR=%LOCALAPPDATA%\Programs\nodejs\node_modules\9router\app\.next-cli-build\static\css"

echo ==================================================
echo  9Router Rollback: Kembalikan UI Liquid Glass Asli
echo ==================================================
echo.

if not defined CSS_DIR goto :missing_dir
if not exist "%CSS_DIR%" goto :missing_dir

echo [1/2] Mencari file CSS utama 9router...
pushd "%CSS_DIR%"
for /f "delims=" %%F in ('node -e "const fs=require('fs');const match=fs.readdirSync('.').filter(f=>f.endsWith('.css')).find(f=>fs.readFileSync(f,'utf8').includes('.lg-glass'));if(!match)process.exit(2);console.log(match);"') do set "CSS_FILE=%%F"
popd

if not defined CSS_FILE goto :missing_target
set "TARGET=%CSS_DIR%\%CSS_FILE%"
if not exist "%TARGET%" goto :missing_target
echo [OK] Target ditemukan: %TARGET%

set "BACKUP=%TARGET%.bak"
if not exist "%BACKUP%" goto :no_backup

echo [2/2] Mengembalikan file dari backup asli...
copy /y "%BACKUP%" "%TARGET%" >nul
if errorlevel 1 goto :copy_err
echo [OK] File dipulihkan dari: %BACKUP%
goto :done

:no_backup
echo [2/2] Backup tidak ditemukan, menghapus blok patch secara langsung...
"%NODE_EXE%" -e "const fs=require('fs');const p=process.argv[1];let s=fs.readFileSync(p,'utf8');const start='/* 9ROUTER_NO_LIQUID_GLASS_START */';const end='/* 9ROUTER_NO_LIQUID_GLASS_END */';const i=s.indexOf(start);const j=s.indexOf(end);if(i===-1||j===-1){console.log('[INFO] File sudah dalam kondisi asli.');process.exit(0);}s=s.slice(0,i).replace(/\n+$/,'')+s.slice(j+end.length).replace(/^\n+/,'');fs.writeFileSync(p,s,'utf8');console.log('[OK] Patch berhasil dihapus.');" "%TARGET%"
if errorlevel 1 goto :rollback_err

:done
echo.
echo [SUKSES] Rollback selesai. UI Liquid Glass kembali ke kondisi asli.
echo PENTING: Refresh / hard-reload tab Chrome (Ctrl+Shift+R) agar CSS asli dimuat.
echo.
if not "%~1"=="--nopause" pause
exit /b 0

:missing_node
echo [ERROR] Node.js tidak ditemukan di PATH maupun lokasi standar Windows.
if not "%~1"=="--nopause" pause
exit /b 1

:missing_dir
echo [ERROR] Folder CSS 9router tidak ditemukan secara otomatis.
echo Pastikan 9router sudah terpasang secara global via npm.
if not "%~1"=="--nopause" pause
exit /b 1

:missing_target
echo [ERROR] File CSS dengan class .lg-glass tidak ditemukan di:
echo %CSS_DIR%
if not "%~1"=="--nopause" pause
exit /b 1

:copy_err
echo [ERROR] Gagal menyalin backup! Jalankan sebagai Administrator jika perlu.
if not "%~1"=="--nopause" pause
exit /b 1

:rollback_err
echo [ERROR] Rollback gagal! Jalankan sebagai Administrator jika perlu.
if not "%~1"=="--nopause" pause
exit /b 1
