@echo off
setlocal
cd /d "%~dp0"
set CI=true
set FLUTTER_SUPPRESS_ANALYTICS=true
where flutter >nul 2>nul
if errorlevel 1 (
  echo Flutter SDK was not found on PATH. Install Flutter 3.38.10 or newer first.
  pause
  exit /b 1
)
call flutter pub get --enforce-lockfile
if errorlevel 1 goto failed
call flutter run -d windows
if errorlevel 1 goto failed
exit /b 0
:failed
echo The game could not be started. See the error above.
pause
exit /b 1
