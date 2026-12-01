@echo off
rem Start the local Elsword servers (tools_local\build\servers.ps1)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools_local\build\servers.ps1" start
pause
