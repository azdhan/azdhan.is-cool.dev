@echo off
setlocal
cd /d "%~dp0"

set "MSG=%~1"
if "%MSG%"=="" set "MSG=update site"

set "BASH=%ProgramFiles%\Git\bin\bash.exe"
if not exist "%BASH%" set "BASH=%ProgramFiles(x86)%\Git\bin\bash.exe"
if not exist "%BASH%" set "BASH=%LOCALAPPDATA%\Programs\Git\bin\bash.exe"
if not exist "%BASH%" (
  echo Git Bash not found. Install Git for Windows, or edit this file with the correct bash.exe path.
  pause
  exit /b 1
)

"%BASH%" publish.sh "%MSG%"
if errorlevel 1 (
  echo.
  echo Publish failed. Check the error above.
  pause
  exit /b 1
)

echo.
echo Done. Live at https://azdhan.is-cool.dev/
pause
