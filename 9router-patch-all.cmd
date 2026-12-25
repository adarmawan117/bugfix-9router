@echo off
setlocal

echo ==================================================
echo  9Router Bugfix Suite: Terapkan Semua Patch
echo ==================================================
echo.

echo [1/4] Patch Sumopod [400 maxItems]...
call "%~dp0sumopod\9router-patch-sumopod.cmd" --nopause
if errorlevel 1 goto :err_sumopod

echo.
echo [2/4] Patch Unstyle [Matikan Liquid Glass]...
call "%~dp0unstyle\9router-disable-liquid-glass.cmd" --nopause
if errorlevel 1 goto :err_unstyle

echo.
echo [3/4] Patch MITM Gzip [Dekompresi Request]...
call "%~dp0mitm-gzip\9router-patch-mitm-gzip.cmd" --nopause
if errorlevel 1 goto :err_mitm

echo.
echo [4/4] Patch Antigravity Thought Signature [400 missing thought_signature]...
call "%~dp0antigravity-thought-signature\9router-patch-thought-signature.cmd" --nopause
if errorlevel 1 goto :err_thought_sig

echo.
echo ==================================================
echo  [SUKSES] Semua patch 9Router selesai diterapkan!
echo  PENTING:
echo   - Restart 9Router dan MITM Proxy
echo   - Restart Antigravity IDE jika masih terbuka
echo   - Hard-reload tab dashboard [Ctrl+Shift+R]
echo ==================================================
echo.
if not "%~1"=="--nopause" pause
exit /b 0

:err_sumopod
echo [ERROR] Gagal pada patch Sumopod.
if not "%~1"=="--nopause" pause
exit /b 1

:err_unstyle
echo [ERROR] Gagal pada patch Unstyle.
if not "%~1"=="--nopause" pause
exit /b 1

:err_mitm
echo [ERROR] Gagal pada patch MITM Gzip.
if not "%~1"=="--nopause" pause
exit /b 1

:err_thought_sig
echo [ERROR] Gagal pada patch Antigravity Thought Signature.
if not "%~1"=="--nopause" pause
exit /b 1
