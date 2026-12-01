@echo off
rem Start the local Elsword: servers (if they are not running) and the 64-bit client
powershell -NoProfile -ExecutionPolicy Bypass -Command "& '%~dp0tools_local\build\servers.ps1' status | Out-String -OutVariable s | Out-Null; if ($s -notmatch '5/5') { & '%~dp0tools_local\build\servers.ps1' start }; Start-Process -FilePath '%~dp0client\data\x64\x2.exe' -ArgumentList 'pxk19slammsu286nfha02kpqnf729ck' -WorkingDirectory '%~dp0client\data'"
