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
echo  9Router Patch: Matikan Liquid Glass ^& Animasi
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
if exist "%BACKUP%" goto :has_backup

copy /y "%TARGET%" "%BACKUP%" >nul
if errorlevel 1 goto :backup_err
echo [OK] Backup asli disimpan di: %BACKUP%
goto :apply_patch

:has_backup
echo [INFO] Backup asli sudah ada: %BACKUP%

:apply_patch
echo [2/2] Menerapkan CSS override ringan...
"%NODE_EXE%" -e "const fs=require('fs');const p=process.argv[1];let s=fs.readFileSync(p,'utf8');const start='/* 9ROUTER_NO_LIQUID_GLASS_START */';const end='/* 9ROUTER_NO_LIQUID_GLASS_END */';if(s.includes(start)){console.log('[INFO] Patch sudah terpasang sebelumnya.');process.exit(0);}const patch='\n'+start+'\n'+':root{--lg-blur:0px;--lg-blur-strong:0px;--lg-sheen:none;--lg-sheen-soft:none;--lg-shadow:0 1px 2px rgba(0,0,0,0.06);--lg-shadow-lift:0 2px 6px rgba(0,0,0,0.08);--lg-tint:#ffffff;--lg-tint-strong:#ffffff;--lg-tint-clear:#f8fafc;--lg-surface-tint:#ffffff;--lg-pane-tint:#ffffff;--lg-pane-flow-tint:#f8fafc;}\n'+'.dark,[data-theme=\"dark\"]{--lg-blur:0px;--lg-blur-strong:0px;--lg-sheen:none;--lg-sheen-soft:none;--lg-shadow:0 1px 2px rgba(0,0,0,0.35);--lg-shadow-lift:0 2px 6px rgba(0,0,0,0.45);--lg-tint:#2c2c2e;--lg-tint-strong:#202022;--lg-tint-clear:#27272a;--lg-surface-tint:#2c2c2e;--lg-pane-tint:#202022;--lg-pane-flow-tint:#2c2c2e;}\n'+'*,*::before,*::after{-webkit-backdrop-filter:none !important;backdrop-filter:none !important;animation-duration:0.001ms !important;animation-iteration-count:1 !important;transition-duration:0s !important;scroll-behavior:auto !important;}\n'+'.lg-stage{background-image:none !important;background-color:#f4f4f5 !important;}\n'+'.dark .lg-stage,[data-theme=\"dark\"] .lg-stage{background-color:#18181a !important;}\n'+'.lg-ambient,.lg-ambient::after,.lg-stage::before,.lg-stage::after,.lg-blob,.lg-blob-1,.lg-blob-2,.lg-blob-3{display:none !important;content:none !important;filter:none !important;mix-blend-mode:normal !important;will-change:auto !important;}\n'+'.topology-router-aura,.blur,[class*=\"blur-\"]{filter:none !important;}\n'+'.lg-glass,.lg-glass-strong,.lg-glass-clear,.lg-surface,.lg-menu,.lg-toast,.lg-elevated,.bg-vibrancy{background-color:var(--lg-surface-tint) !important;background-image:none !important;will-change:auto !important;}\n'+'.lg-pane{background-color:var(--lg-pane-tint) !important;background-image:none !important;will-change:auto !important;}\n'+end+'\n';fs.writeFileSync(p,s+patch,'utf8');console.log('[OK] Patch CSS berhasil diterapkan.');" "%TARGET%"
if errorlevel 1 goto :patch_err

echo.
echo [SUKSES] Liquid Glass ^& animasi berat berhasil dimatikan.
echo PENTING: Refresh / hard-reload tab Chrome (Ctrl+Shift+R) agar CSS baru dimuat.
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

:backup_err
echo [ERROR] Gagal membuat backup! Jalankan sebagai Administrator jika perlu.
if not "%~1"=="--nopause" pause
exit /b 1

:patch_err
echo [ERROR] Patch gagal diterapkan! Jalankan sebagai Administrator jika perlu.
if not "%~1"=="--nopause" pause
exit /b 1
