@echo off
rem update.bat - brings this game copy up to date (testers). Close the game first.
rem 1. stops the servers  2. git pull (repository files)  3. download_game_files.ps1 (changed .kom files)  4. run_db_updates.ps1 (database fixes)
cd /d "%~dp0"
if not exist ".git" (
  echo This folder is not the GitHub copy - nothing to update.
  pause
  exit /b 1
)
echo [1/4] Stopping the servers...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools_local\build\servers.ps1" stop
echo [2/4] git pull...
git pull
if errorlevel 1 (
  echo git pull failed - fix the message above, then run update.bat again.
  pause
  exit /b 1
)
echo [3/4] Downloading changed game files...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0download_game_files.ps1"
echo [4/4] Database updates...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_db_updates.ps1"
echo.
echo Update done. Start the game with start_game.bat.
pause
