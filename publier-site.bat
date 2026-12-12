@echo off
setlocal
cd /d "%~dp0"

where gh >nul 2>nul || (echo [ERREUR] GitHub CLI introuvable. Installe-le puis rouvre CMD. & exit /b 1)
where git >nul 2>nul || (echo [ERREUR] Git introuvable. Installe-le puis rouvre CMD. & exit /b 1)

for /f "delims=" %%u in ('gh api user -q .login') do set "GHUSER=%%u"
if "%GHUSER%"=="" (echo [ERREUR] Pas connecte a GitHub. Lance d'abord : gh auth login & exit /b 1)
set "REPO=%GHUSER%.github.io"
echo Compte GitHub : %GHUSER%

if not exist ".git" (
  git init -q
  git config user.name "Abde"
  git config user.email "abderrahimoutahadouchat@gmail.com"
)
git add -A
git commit -q -m "Site VVVici" 2>nul
git branch -M main

gh repo view "%GHUSER%/%REPO%" >nul 2>nul
if errorlevel 1 (
  gh repo create "%REPO%" --public --source . --remote origin --push || exit /b 1
) else (
  git remote get-url origin >nul 2>nul || git remote add origin "https://github.com/%GHUSER%/%REPO%.git"
  git push -u origin main || exit /b 1
)

gh api -X POST "repos/%GHUSER%/%REPO%/pages" -f "source[branch]=main" -f "source[path]=/" >nul 2>nul

echo.
echo ===== OK =====
echo Page d'accueil       : https://%REPO%/
echo Confidentialite      : https://%REPO%/confidentialite.html
echo Domaine autorise     : %REPO%
echo (Le site peut prendre 1-2 minutes pour apparaitre.)
endlocal
