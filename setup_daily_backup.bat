@echo off
rem Run once. Schedules daily_backup.bat every day at 11:00 AM on this PC.
rem If the PC is off or asleep at 11:00, it runs as soon as you log on.
rem Also removes the older auto pull / refresh tasks so only this one runs.
setlocal
set "SCRIPT=%~dp0daily_backup.bat"
for %%T in ("Grocery Dashboard Auto Pull" "Grocery Dashboard Auto Pull 9AM" "Grocery Dashboard Auto Pull 12PM" "Grocery Dashboard Refresh 0930" "Grocery Dashboard Refresh 1230") do schtasks /Delete /F /TN %%T >nul 2>nul

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$a = New-ScheduledTaskAction -Execute '%SCRIPT%' -WorkingDirectory '%~dp0';" ^
  "$t = New-ScheduledTaskTrigger -Daily -At 11:00;" ^
  "$s = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 30);" ^
  "Register-ScheduledTask -TaskName 'Grocery Dashboard Daily Backup 11AM' -Action $a -Trigger $t -Settings $s -Force | Out-Null"
if errorlevel 1 (
  echo Could not create the task. Right-click this file and choose "Run as administrator".
) else (
  echo Done. Daily backup + GitHub push runs every day at 11:00 AM.
  echo Running it once now...
  call "%SCRIPT%"
  echo Check backup.log in this folder for the result.
)
pause
