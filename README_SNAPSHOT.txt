Elsword snapshot 2026-12-02 20:28
Run-only copy: the client, the five servers and the four databases (no source, no tools, no backups).
To use it:
 1. Put this folder anywhere (any name); keep the folders inside it as they are. See REQUIREMENTS.md.
 2. SQL Server Express instance .\SQLEXPRESS: restore database\Account.bak, ES_BILLING.bak, Game01.bak, Statistics.bak
    (RESTORE DATABASE [Game01] FROM DISK = N'...\Game01.bak' WITH REPLACE, and the same for the other three).
 3. start_game.bat (starts the servers if needed, then the 64-bit client). stop_servers.bat stops the servers.
