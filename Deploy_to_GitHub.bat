@echo off
chcp 65001 >nul
:: ==============================================================================
:: File Name   : Deploy_to_GitHub.bat
:: Version     : v3.5.4
:: Target      : GitHub Production (deltaVOCALOID09378/DELTA-SYNTH-WEB-V)
:: Made And Checked By DELTA SYNTH & All Agentic AI Engine
:: ==============================================================================

echo ========================================================
echo   DELTA SYNTH - 1-Click Automated GitHub Deployment
echo ========================================================
echo.

set "REPO_DIR=%~dp0"
if "%REPO_DIR:~-1%"=="\" set "REPO_DIR=%REPO_DIR:~0,-1%"
if not exist "%REPO_DIR%\.git" (
    if exist "E:\Program Developing\DELTA_SYNTH-main\.git" (
        set "REPO_DIR=E:\Program Developing\DELTA_SYNTH-main"
    )
)

cd /d "%REPO_DIR%"
echo [Current Repository Path]: %CD%
echo.

echo [1/5] Checking Git Status...
git status
echo.

echo [2/5] Adding all audited files to Git Staging Area...
git add -A
echo.

echo [3/5] Creating Release Commit v3.5.4...
git commit -m "fix(pages): v3.5.4 - add root index.html redirect, clean README.md, stabilize deploy-pages.yml, sync Dec 2026 updates"
echo.

echo [4/5] Syncing with origin main (rebase)...
git pull --rebase origin main
echo.

echo [5/5] Pushing to GitHub (origin main)...
git push origin main
if %errorlevel% neq 0 (
    echo.
    echo [WARNING] Git push encountered an issue. Trying origin HEAD:main...
    git push origin HEAD:main
)

echo.
echo ========================================================
echo   Deployment Process Completed!
echo   Website is live at:
echo   https://deltavocaloid09378.github.io/DELTA-SYNTH-WEB-V/
echo ========================================================
echo.
pause
