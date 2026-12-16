@echo off
rem Refreshes the dashboard on this PC.
rem GitHub refreshes the online link by itself every day; this pulls that result down and
rem rebuilds Grocery_Availability_Dashboard.html (open it with a double-click). Log: refresh.log
setlocal
cd /d "%~dp0"
echo. >> refresh.log
echo ===== %date% %time%  refresh started >> refresh.log

set "GIT=git"
where git >nul 2>nul
if errorlevel 1 (
  set "GIT="
  for /d %%D in ("%LOCALAPPDATA%\GitHubDesktop\app-*") do (
    if exist "%%D\resources\app\git\cmd\git.exe" set "GIT=%%D\resources\app\git\cmd\git.exe"
  )
)
if defined GIT (
  rem GitHub is the master copy: take exactly what is on GitHub (your data\*.csv exports are not touched)
  "%GIT%" fetch origin main >> refresh.log 2>&1 && "%GIT%" reset --hard origin/main >> refresh.log 2>&1
) else (
  echo git not found - using the data already in this folder >> refresh.log
)

set "PY="
where py >nul 2>nul && set "PY=py -3"
if not defined PY ( where python >nul 2>nul && set "PY=python" )
if not defined PY (
  echo %date% %time%  ERROR: Python not found. Install Python 3 from python.org and tick "Add to PATH". >> refresh.log
  echo Python not found - see refresh.log
  exit /b 1
)
%PY% make_dashboard.py >> refresh.log 2>&1
echo ===== %date% %time%  refresh done >> refresh.log
echo Dashboard refreshed - open Grocery_Availability_Dashboard.html
endlocal
