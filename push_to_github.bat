@echo off
chcp 65001 >nul
echo ============================================
echo   PUSH FFVNSimulator TO GITHUB (AUTO IPA)
echo ============================================
echo.
set /p REPO_URL=Dan link GitHub repo (vd: https://github.com/user/ffvn-sim.git): 
if "%REPO_URL%"=="" (
    echo [LOI] Chua nhap link repo!
    pause
    exit /b 1
)

where git >nul 2>&1
if errorlevel 1 (
    echo [LOI] May chua cai Git. Tai tai: https://git-scm.com/download/win
    pause
    exit /b 1
)

if not exist ".git" (
    git init
)
git add -A
git commit -m "Initial commit: FFVN Simulator + GitHub Actions IPA build"
git branch -M main
git remote remove origin >nul 2>&1
git remote add origin %REPO_URL%
git push -u origin main --force

echo.
echo [XONG] Mo tab Actions tren GitHub de tai file FFVNSimulator.ipa!
pause
