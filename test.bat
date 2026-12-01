@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"
set PYTHONUTF8=1
set PYTHONIOENCODING=utf-8

where py >nul 2>nul
if errorlevel 1 (
  echo.
  echo [ERROR] Python is not installed. Python 3.9+ is REQUIRED.
  echo         Install from https://www.python.org/downloads/windows/
  echo         and CHECK "Add python.exe to PATH" on the first screen.
  echo.
  start "" "https://www.python.org/downloads/windows/"
  pause
  exit /b 1
)

if "%KCI_API_KEY%"=="" set /p KCI_API_KEY=KCI API key: 

echo.
echo === Connection check ===
py -3 research_mcp.py --check
echo.
echo === Sample search (takes 10-20 seconds) ===
py -3 research_mcp.py --test
echo.
pause
