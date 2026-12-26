@echo off
cd /d "%~dp0"
where flutter >nul 2>nul
if errorlevel 1 (
  echo Flutter was not found in PATH.
  echo Open a terminal with Flutter configured, then run: flutter run -d chrome
  pause
  exit /b 1
)
flutter run -d chrome
pause
