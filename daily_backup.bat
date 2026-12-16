@echo off
rem Daily 11:00 AM job on the office PC (scheduled by setup_daily_backup.bat).
rem   1. takes the latest version from GitHub
rem   2. reads the "Grocery Extract" Google Sheet tab and saves the day as a backup:
rem        data\Grocery_YYYY-MM-DD.csv          (Excel copy, stays on this PC)
rem        data\daily\Grocery_YYYY-MM-DD.csv.gz (goes to GitHub)
rem   3. pushes the new day to GitHub - GitHub then rebuilds the online dashboard (same link)
rem   4. rebuilds Grocery_Availability_Dashboard.html on this PC
rem Log: backup.log in this folder.
setlocal
cd /d "%~dp0"
set "LOG=backup.log"
echo. >> "%LOG%"
echo ===== %date% %time%  daily backup started >> "%LOG%"

rem ---- find git (Git for Windows, else the one inside GitHub Desktop)
set "GIT=git"
where git >nul 2>nul
if errorlevel 1 (
  set "GIT="
  for /d %%D in ("%LOCALAPPDATA%\GitHubDesktop\app-*") do (
    if exist "%%D\resources\app\git\cmd\git.exe" set "GIT=%%D\resources\app\git\cmd\git.exe"
  )
)
rem ---- find python
set "PY="
where py >nul 2>nul && set "PY=py -3"
if not defined PY ( where python >nul 2>nul && set "PY=python" )
if not defined PY (
  echo %date% %time%  ERROR: Python not found. Install Python 3 from python.org and tick "Add to PATH". >> "%LOG%"
  exit /b 1
)
%PY% -c "import pandas" >nul 2>nul || %PY% -m pip install --quiet pandas openpyxl >> "%LOG%" 2>&1

rem ---- 1. match GitHub (your own data\*.csv exports are not touched)
if defined GIT (
  "%GIT%" fetch origin main >> "%LOG%" 2>&1 && "%GIT%" reset --hard origin/main >> "%LOG%" 2>&1
) else (
  echo git not found - backup will be saved here but not pushed >> "%LOG%"
)

rem ---- 2. save the day from the sheet
set "SAVE_PLAIN_CSV=1"
%PY% fetch_sheet.py >> "%LOG%" 2>&1

rem ---- 3. push the new day
if defined GIT (
  "%GIT%" add data/daily >> "%LOG%" 2>&1
  "%GIT%" diff --cached --quiet
  if errorlevel 1 (
    "%GIT%" -c user.name="Sakthi-kpn" -c user.email="Sakthi-kpn@users.noreply.github.com" commit -m "Daily backup %date%" >> "%LOG%" 2>&1
    "%GIT%" push origin main >> "%LOG%" 2>&1 || ( "%GIT%" pull --rebase origin main >> "%LOG%" 2>&1 && "%GIT%" push origin main >> "%LOG%" 2>&1 )
    if errorlevel 1 (
      echo PUSH FAILED - open GitHub Desktop once and sign in, then run this file again. The 11:45 GitHub run will try the sheet itself. >> "%LOG%"
    ) else (
      echo Pushed - the online dashboard updates in about 2 minutes >> "%LOG%"
    )
  ) else (
    echo No new day to push >> "%LOG%"
  )
)

rem ---- 4. rebuild the double-click dashboard on this PC
%PY% build_data.py data data.json >> "%LOG%" 2>&1 && %PY% make_dashboard.py >> "%LOG%" 2>&1
if defined GIT "%GIT%" checkout -- data.json >nul 2>nul
echo ===== %date% %time%  daily backup done >> "%LOG%"
endlocal
