@echo off
REM ==============================================================================
REM File Name: Test_And_Push_Main.bat
REM Version: 1.0
REM Target Location: tools\Test_And_Push_Main.bat (or Project Root)
REM Purpose: Run npm test verification and automatically push to GitHub main branch
REM Made And Checked By DELTA SYNTH & All Code Agentic AI Engine
REM [ Original by "Patiphat Wongyai (DELTA SYNTH)" ]
REM ==============================================================================

setlocal EnableExtensions EnableDelayedExpansion
title DELTA SYNTH - Automated Test and Git Push (main)

REM Resolve project root directory automatically
cd /d "%~dp0"
if not exist "package.json" (
    if exist "..\package.json" (
        cd /d "%~dp0.."
    )
)

if not exist "package.json" (
    echo [ERROR] package.json not found. Please place this script in the project root or tools folder.
    pause
    exit /b 1
)

echo ==============================================================================
echo   DELTA-SYNTH-WEB-V : Automated Verification and Deployment to main
echo   Working Directory : %CD%
echo ==============================================================================
echo.

REM 1. Verify required tools
where npm >nul 2>&1
if errorlevel 1 (
    echo [ERROR] npm is not installed or not available in PATH.
    pause
    exit /b 1
)

where git >nul 2>&1
if errorlevel 1 (
    echo [ERROR] git is not installed or not available in PATH.
    pause
    exit /b 1
)

REM 2. Run automated test suite
echo [STEP 1/4] Running npm test...
call npm test
if errorlevel 1 (
    echo.
    echo [FAILED] npm test failed. Push aborted to protect the main branch.
    pause
    exit /b 1
)
echo [OK] All tests passed successfully.
echo.

REM 3. Verify Git branch is main
echo [STEP 2/4] Checking current Git branch...
for /f "delims=" %%B in ('git rev-parse --abbrev-ref HEAD 2^>nul') do set "CURRENT_BRANCH=%%B"

if /i not "!CURRENT_BRANCH!"=="main" (
    echo [ERROR] Current branch is "!CURRENT_BRANCH!". Please switch to "main" before running this script.
    pause
    exit /b 1
)
echo [OK] Active branch confirmed: main
echo.

REM 4. Check for changes and commit
echo [STEP 3/4] Checking working tree status...
set "HAS_CHANGES="
for /f "delims=" %%S in ('git status --porcelain') do set "HAS_CHANGES=1"

if defined HAS_CHANGES (
    git status -s
    echo.
    set "COMMIT_MSG="
    set /p "COMMIT_MSG=Enter commit message (leave blank for default): "
    if "!COMMIT_MSG!"=="" (
        set "COMMIT_MSG=Update DELTA-SYNTH-WEB-V (verified by npm test)"
    )

    echo Staging all changes...
    git add -A
    if errorlevel 1 (
        echo [ERROR] git add failed.
        pause
        exit /b 1
    )

    echo Committing changes...
    git commit -m "!COMMIT_MSG!"
    if errorlevel 1 (
        echo [ERROR] git commit failed.
        pause
        exit /b 1
    )
    echo [OK] Changes committed.
) else (
    echo [INFO] No uncommitted changes found. Proceeding to sync and push...
)
echo.

REM 5. Sync with remote and push to main
echo [STEP 4/4] Syncing and pushing to origin/main...
git pull --rebase origin main
if errorlevel 1 (
    echo [ERROR] git pull --rebase failed. Please resolve conflicts manually.
    pause
    exit /b 1
)

git push origin main
if errorlevel 1 (
    echo [ERROR] git push failed. Please check your network or GitHub credentials.
    pause
    exit /b 1
)

echo.
echo ==============================================================================
echo   [SUCCESS] DELTA-SYNTH-WEB-V has been tested and pushed to origin/main.
echo ==============================================================================
pause
exit /b 0