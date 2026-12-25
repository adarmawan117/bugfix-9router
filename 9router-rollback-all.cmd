@echo off
setlocal

echo ==================================================
echo  9Router Bugfix Suite: Rollback Semua Patch
echo ==================================================
echo.

echo [1/4] Rollback Sumopod...
call "%~dp0sumopod\9router-rollback-sumopod.cmd" --nopause
if errorlevel 1 goto :err_sumopod

echo.
echo [2/4] Rollback Unstyle...
call "%~dp0unstyle\9router-rollback-liquid-glass.cmd" --nopause
if errorlevel 1 goto :err_unstyle

echo.
echo [3/4] Rollback MITM Gzip...
call "%~dp0mitm-gzip\9router-rollback-mitm-gzip.cmd" --nopause
if errorlevel 1 goto :err_mitm

echo.
echo [4/4] Rollback Antigravity Thought Signature...
call "%~dp0antigravity-thought-signature\9router-rollback-thought-signature.cmd" --nopause
if errorlevel 1 goto :err_thought_sig

echo.
echo ==================================================
echo  [SUKSES] Semua rollback 9Router selesai!
echo  PENTING: Restart 9Router, MITM Proxy, dan refresh browser.
echo ==================================================
echo.
if not "%~1"=="--nopause" pause
exit /b 0

:err_sumopod
echo [ERROR] Gagal rollback Sumopod.
if not "%~1"=="--nopause" pause
exit /b 1

:err_unstyle
echo [ERROR] Gagal rollback Unstyle.
if not "%~1"=="--nopause" pause
exit /b 1

:err_mitm
echo [ERROR] Gagal rollback MITM Gzip.
if not "%~1"=="--nopause" pause
exit /b 1

:err_thought_sig
echo [ERROR] Gagal rollback Antigravity Thought Signature.
if not "%~1"=="--nopause" pause
exit /b 1
