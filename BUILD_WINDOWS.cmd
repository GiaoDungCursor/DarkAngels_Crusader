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
call flutter analyze --no-fatal-infos
if errorlevel 1 goto failed
call flutter test --reporter expanded
if errorlevel 1 goto failed
call flutter build windows --release
if errorlevel 1 goto failed
echo Build complete: build\windows\x64\runner\Release
start "" "build\windows\x64\runner\Release"
exit /b 0
:failed
echo Build stopped. See the error above.
pause
exit /b 1
