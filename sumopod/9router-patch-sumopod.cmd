@echo off
setlocal

set "TARGET=%ProgramFiles%\FlyEnv-Data\env\node\node_modules\9router\app\.next-cli-build\server\chunks\5330.js"
set "BACKUP=%TARGET%.bak"
set "NODE_EXE=%ProgramFiles%\FlyEnv-Data\env\node\node.exe"
if not exist "%NODE_EXE%" set "NODE_EXE=node"

echo ==================================================
echo  9Router Patch: Sumopod / OpenAI / Codex Tools
echo ==================================================
echo.

if not exist "%TARGET%" goto :missing_target
if exist "%BACKUP%" goto :has_backup

echo [1/3] Membuat backup file asli...
copy /y "%TARGET%" "%BACKUP%" >nul
if errorlevel 1 goto :backup_err
echo [OK] Backup tersimpan di: %BACKUP%
goto :apply_patch

:has_backup
echo [1/3] Backup asli sudah ada: %BACKUP%

:apply_patch
echo [2/3] Menerapkan patch pada 5330.js...
"%NODE_EXE%" -e "const fs=require('fs');const p=process.argv[1];let s=fs.readFileSync(p,'utf8');let changed=false;const m0='\"string\"==typeof a&&(a.startsWith(\"openai-compatible-\")||a.startsWith(\"anthropic-compatible-\"))&&Array.isArray(c.tools)&&h(c.tools);';const m1='\"string\"==typeof a&&(a===\"codex\"||a===\"openai\"||a.startsWith(\"openai-compatible-\")||a.startsWith(\"anthropic-compatible-\"))&&Array.isArray(c.tools)&&h(c.tools);';const m2='\"string\"==typeof a&&(a===\"codex\"||a===\"chatgpt\"||a===\"openai\"||a.startsWith(\"openai-compatible-\")||a.startsWith(\"anthropic-compatible-\"))&&Array.isArray(c.tools)&&h(c.tools);';if(s.includes(m1)){s=s.replace(m1,m2);changed=true;}else if(s.includes(m0)){s=s.replace(m0,m2);changed=true;}else if(!s.includes(m2)){const t='function i(a,b,c){if(!b||!c||\"object\"!=typeof c)return c;';if(!s.includes(t)){console.error('[ERROR] Target 74379 tidak ditemukan. Kemungkinan versi 9router berbeda.');process.exit(2);}s=s.replace(t,t+m2);changed=true;}const codexDup='this._currentSessionId=null}transformRequest(a,b){return b&&\"object\"==typeof b?c(74379).c(this.provider,a,b):b}buildHeaders';const codexOrig='this._currentSessionId=null}buildHeaders';if(s.includes(codexDup)){s=s.replace(codexDup,codexOrig);changed=true;}const pOld='if(\"default\"===f||\"enum\"===f){e[f]=g;continue}let b=a(g,c);';const pNew='if(\"default\"===f||\"enum\"===f){e[f]=g;continue}if(\"string\"==typeof g&&g.trim()&&/^(min|max)(imum|Length|Items|Properties)$|^multipleOf$/.test(f)&&Number.isFinite(+g)){e[f]=Number(g),d=!0;continue}let b=a(g,c);';if(s.includes(pOld)){s=s.replace(pOld,pNew);changed=true;}else if(!s.includes(pNew)){console.error('[ERROR] Target CodexExecutor p() tidak ditemukan.');process.exit(2);}const gptOld='transformRequest(a,b){return n(a,b)}refreshCredentials';const gptNew='transformRequest(a,b){return n(a,b&&\"object\"==typeof b?c(74379).c(this.provider,a,b):b)}refreshCredentials';if(s.includes(gptOld)){s=s.replace(gptOld,gptNew);changed=true;}else if(!s.includes(gptNew)){console.error('[ERROR] Target ChatGptExecutor tidak ditemukan.');process.exit(2);}if(!changed){console.log('[INFO] Semua patch sudah terpasang sebelumnya.');process.exit(0);}fs.writeFileSync(p,s,'utf8');console.log('[OK] Patch berhasil ditulis (74379 + CodexExecutor.p + ChatGptExecutor).');" "%TARGET%"
if errorlevel 1 goto :patch_err

echo [3/3] Memverifikasi sintaks JavaScript...
"%NODE_EXE%" --check "%TARGET%"
if errorlevel 1 goto :syntax_err

echo.
echo [SUKSES] Patch aktif dan lolos verifikasi sintaks.
echo PENTING: Restart 9router Anda agar perubahan langsung berlaku.
echo.
if not "%~1"=="--nopause" pause
exit /b 0

:missing_target
echo [ERROR] File target tidak ditemukan:
echo %TARGET%
if not "%~1"=="--nopause" pause
exit /b 1

:backup_err
echo [ERROR] Gagal membuat backup!
if not "%~1"=="--nopause" pause
exit /b 1

:patch_err
echo [ERROR] Patch gagal diterapkan!
if not "%~1"=="--nopause" pause
exit /b 1

:syntax_err
echo [ERROR] Verifikasi sintaks gagal! Mengembalikan backup...
copy /y "%BACKUP%" "%TARGET%" >nul
if not "%~1"=="--nopause" pause
exit /b 1
