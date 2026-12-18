@echo off
setlocal

set "TARGET=%ProgramFiles%\FlyEnv-Data\env\node\node_modules\9router\app\.next-cli-build\server\chunks\5330.js"
set "BACKUP=%TARGET%.bak"
set "NODE_EXE=%ProgramFiles%\FlyEnv-Data\env\node\node.exe"
if not exist "%NODE_EXE%" set "NODE_EXE=node"

echo ==================================================
echo  9Router Rollback: Kembalikan 5330.js ke Asli
echo ==================================================
echo.

if not exist "%TARGET%" goto :missing_target
if not exist "%BACKUP%" goto :no_backup

echo [1/2] Mengembalikan file dari backup asli...
copy /y "%BACKUP%" "%TARGET%" >nul
if errorlevel 1 goto :copy_err
echo [OK] File dipulihkan dari: %BACKUP%
goto :verify_syntax

:no_backup
echo [1/2] File backup tidak ditemukan, mencoba menghapus patch secara langsung...
"%NODE_EXE%" -e "const fs=require('fs');const p=process.argv[1];let s=fs.readFileSync(p,'utf8');const m2='\"string\"==typeof a&&(a===\"codex\"||a===\"chatgpt\"||a===\"openai\"||a.startsWith(\"openai-compatible-\")||a.startsWith(\"anthropic-compatible-\"))&&Array.isArray(c.tools)&&h(c.tools);';const m1='\"string\"==typeof a&&(a===\"codex\"||a===\"openai\"||a.startsWith(\"openai-compatible-\")||a.startsWith(\"anthropic-compatible-\"))&&Array.isArray(c.tools)&&h(c.tools);';const m0='\"string\"==typeof a&&(a.startsWith(\"openai-compatible-\")||a.startsWith(\"anthropic-compatible-\"))&&Array.isArray(c.tools)&&h(c.tools);';const codexNew='this._currentSessionId=null}transformRequest(a,b){return b&&\"object\"==typeof b?c(74379).c(this.provider,a,b):b}buildHeaders';const codexOld='this._currentSessionId=null}buildHeaders';const pNew='if(\"default\"===f||\"enum\"===f){e[f]=g;continue}if(\"string\"==typeof g&&g.trim()&&/^(min|max)(imum|Length|Items|Properties)$|^multipleOf$/.test(f)&&Number.isFinite(+g)){e[f]=Number(g),d=!0;continue}let b=a(g,c);';const pOld='if(\"default\"===f||\"enum\"===f){e[f]=g;continue}let b=a(g,c);';const gptNew='transformRequest(a,b){return n(a,b&&\"object\"==typeof b?c(74379).c(this.provider,a,b):b)}refreshCredentials';const gptOld='transformRequest(a,b){return n(a,b)}refreshCredentials';const next=s.replace(m2,'').replace(m1,'').replace(m0,'').replace(codexNew,codexOld).replace(pNew,pOld).replace(gptNew,gptOld);if(next===s){console.log('[INFO] File sudah dalam kondisi asli.');process.exit(0);}fs.writeFileSync(p,next,'utf8');console.log('[OK] Patch berhasil dihapus.');" "%TARGET%"
if errorlevel 1 goto :rollback_err

:verify_syntax
echo [2/2] Memverifikasi sintaks JavaScript...
"%NODE_EXE%" --check "%TARGET%"
if errorlevel 1 goto :syntax_err

echo.
echo [SUKSES] Rollback selesai. File 5330.js kembali ke kondisi asli.
echo PENTING: Restart 9router Anda agar perubahan langsung berlaku.
echo.
if not "%~1"=="--nopause" pause
exit /b 0

:missing_target
echo [ERROR] File target tidak ditemukan:
echo %TARGET%
if not "%~1"=="--nopause" pause
exit /b 1

:copy_err
echo [ERROR] Gagal menyalin backup!
if not "%~1"=="--nopause" pause
exit /b 1

:rollback_err
echo [ERROR] Rollback gagal!
if not "%~1"=="--nopause" pause
exit /b 1

:syntax_err
echo [ERROR] Verifikasi sintaks gagal setelah rollback!
if not "%~1"=="--nopause" pause
exit /b 1
