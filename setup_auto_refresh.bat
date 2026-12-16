@echo off
rem Run once. Creates Windows scheduled tasks that run refresh_dashboard.bat
rem every day at 9:30 AM, with a backup at 12:30 PM (in case the sheet updates late).
setlocal
set "SCRIPT=%~dp0refresh_dashboard.bat"
schtasks /Create /F /TN "Grocery Dashboard Refresh 0930" /SC DAILY /ST 09:30 /TR "\"%SCRIPT%\"" >nul
set E1=%errorlevel%
schtasks /Create /F /TN "Grocery Dashboard Refresh 1230" /SC DAILY /ST 12:30 /TR "\"%SCRIPT%\"" >nul
set E2=%errorlevel%
if not "%E1%%E2%"=="00" (
  echo Could not create the tasks. Right-click this file and choose "Run as administrator".
) else (
  echo Done. The dashboard refreshes daily at 9:30 AM, backup at 12:30 PM.
  echo Running it once now...
  call "%SCRIPT%"
  echo Check refresh.log in this folder for the result.
)
pause
