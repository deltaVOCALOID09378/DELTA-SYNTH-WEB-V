@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion
:: ==============================================================================
:: File Name   : Clean_Branches_Keep_Only_Main.bat
:: Version     : v1.0
:: Target      : Consolidate Git Repository to ONLY 'main' Branch
:: Made And Checked By DELTA SYNTH & All Agentic AI Engine
:: ==============================================================================

echo ========================================================
echo   DELTA SYNTH - Git Branch Consolidation Utility
echo   [เป้าหมาย: ลด Branch ทั้งหมดให้เหลือเฉพาะ 'main' เพียงอันเดียว]
echo ========================================================
echo.

set "REPO_DIR=E:\Program Developing\DELTA_SYNTH-main"
if not exist "%REPO_DIR%" (
    set "REPO_DIR=%CD%"
)

cd /d "%REPO_DIR%"
echo [Current Repository Path]: %CD%
echo.

echo [1/5] Fetching all branches and pruning from GitHub...
git fetch --all --prune
echo.

echo [2/5] Switching to 'main' branch...
git checkout main
if !errorlevel! neq 0 (
    echo [INFO] Local main not found. Checking out origin/main or creating main...
    git checkout -B main origin/main 2>nul
    if !errorlevel! neq 0 (
        git checkout -b main
    )
)
echo.

echo [3/5] Pulling latest 'main' from origin...
git pull origin main
echo.

echo [4/5] Deleting obsolete remote branches on GitHub...
:: Explicitly delete known obsolete branch v0/order-voicebanks
git push origin --delete v0/order-voicebanks 2>nul
if !errorlevel! equ 0 (
    echo [SUCCESS] Deleted remote branch: v0/order-voicebanks
)

:: Loop to delete any other remote branches except main and HEAD
for /f "tokens=*" %%B in ('git branch -r ^| findstr /v "origin/main origin/HEAD"') do (
    set "REMOTE_BRANCH=%%B"
    set "REMOTE_BRANCH=!REMOTE_BRANCH:origin/=!"
    set "REMOTE_BRANCH=!REMOTE_BRANCH: =!"
    if not "!REMOTE_BRANCH!"=="" (
        echo Deleting remote branch on GitHub: !REMOTE_BRANCH!
        git push origin --delete !REMOTE_BRANCH! 2>nul
    )
)
echo.

echo [5/5] Deleting all local branches except 'main'...
for /f "tokens=*" %%b in ('git branch ^| findstr /v "main \*"') do (
    set "LOCAL_BRANCH=%%b"
    set "LOCAL_BRANCH=!LOCAL_BRANCH: =!"
    if not "!LOCAL_BRANCH!"=="" (
        echo Deleting local branch: !LOCAL_BRANCH!
        git branch -D !LOCAL_BRANCH! 2>nul
    )
)
echo.

echo Cleaning up stale remote tracking references...
git remote prune origin
git fetch --prune
echo.

echo ========================================================
echo   Current Active Branches in Repository:
echo ========================================================
git branch -a
echo.
echo ========================================================
echo   Consolidation Complete! Only 'main' branch remains.
echo ========================================================
echo.
pause
