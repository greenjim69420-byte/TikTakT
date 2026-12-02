# Requirements: playing this TikTakToe-1972-colorized- build

This folder is a ready-to-run copy of a single-player TikTakToe-1972-colorized-. It contains the 64-bit game client, the five game servers, and backups of the four databases. It does **not** contain the source code or the build tools. Nothing needs to be compiled; you only install the prerequisites below, restore the databases, and start it.

## 0. Getting the files

The repository holds everything except the big game files (220 `.kom` files and the server's `Item.lua`, 12 GB in all), which are over GitHub's size limit. Those are attached to the repository's Release **game-files**, and a script puts them in place.

1. Install **Git** and the **GitHub CLI**, then log in with the GitHub account that was invited to this repository:
   ```powershell
   winget install --id Git.Git
   winget install --id GitHub.cli
   gh auth login
   ```
   (`gh auth login`: answer GitHub.com → HTTPS → Yes → Login with a web browser, then paste the code it shows.)
2. Download the repository into a folder of your choice (close and reopen PowerShell first, so the new tools are found):
   ```powershell
   gh repo clone jleeios16/TikTakToe-1972-colorized- D:\Games\TikTakToe-1972-colorized-
   ```
3. Download the big files (about 12 GB; it skips files you already have, so it can be re-run after an interruption):
   ```powershell
   cd D:\Games\TikTakToe-1972-colorized-
   powershell -ExecutionPolicy Bypass -File download_game_files.ps1
   ```

   **Faster alternative for step 3:** if you were given a link to the archive `TikTakToe-1972-colorized-_game_files.7z` (11.5 GB), download it, then right-click it → 7-Zip → **Extract files...** and pick the game folder (`D:\Games\TikTakToe-1972-colorized-`). Allow it to overwrite. It holds the same 221 files in their places. Then run `download_game_files.ps1` once anyway: it checks the fingerprint of each extracted file and only downloads what is missing or newer. (7-Zip: `winget install --id 7zip.7zip`.)

**Updates:** close the game and double-click **`update.bat`** (it stops the servers, runs `git pull`, `download_game_files.ps1` and `run_db_updates.ps1`). By hand: `git pull` in the folder, then `download_game_files.ps1` again, then `run_db_updates.ps1` (database fixes; safe to run every time). Pulling does not touch your characters (they live in SQL Server), but it can replace settings files in `client\data`.

## 1. Computer

| | Needed |
|---|---|
| Operating system | Windows 10 or 11, **64-bit** (the client is 64-bit only) |
| Graphics | Any GPU with DirectX 9 support |
| Disk | About 16 GB for this folder, plus about 1 GB for the restored databases |
| Memory | 16 GB recommended. The servers and the client run on the same PC, and the GameServer loads a 316 MB item script at start. |
| Network | None. Everything runs locally; no internet connection is used for play. |

## 2. Software to install

| Software | Why | Notes |
|---|---|---|
| **Microsoft SQL Server 2025 Express** (or newer) | Holds accounts, characters, inventories and the Item Mall | Free edition. The backups in `database\` were made with SQL Server 2025, so **older versions (2022, 2019 …) cannot restore them.** Instance name must be **`SQLEXPRESS`** (the installer's default for Express). |
| **Microsoft Visual C++ Redistributable 2015–2022, BOTH x64 and x86** (latest) | The 64-bit game client needs the x64 one; the five servers are **32-bit** and need the **x86** one (without it they close right after starting) | `winget install --id Microsoft.VCRedist.2015+.x64` and `winget install --id Microsoft.VCRedist.2015+.x86` |
| **DirectX End-User Runtime (June 2010)** | The client needs the 64-bit `d3dx9_43.dll`, which Windows does not include | Download "DirectX End-User Runtime Web Installer" from Microsoft. |
| Windows PowerShell 5.1 | The start / stop scripts | Already part of Windows. |

The servers reach SQL Server through the **"SQL Server" ODBC driver**, which comes with Windows; nothing extra is needed for that.

## 3. Folder location

Put this folder anywhere and name it anything, for example `D:\Games\TikTakToe-1972-colorized-`. Everything inside finds its files relative to the folder itself.

Keep the folders **inside** it as they are: the servers reach the client's data through the fixed layout `JP_TW_EU_CN_US\Trunk\KncWX2Server\<Server>` → `client\data`. A path with spaces or non-English letters has not been tested; a plain path like the example above is safest.

## 4. SQL Server setup (once)

1. Install SQL Server 2025 Express and keep the instance name `SQLEXPRESS`.
2. Turn on **mixed-mode login** ("SQL Server and Windows Authentication mode"), enable the **`sa`** login (Security → Logins → sa → Properties → Status → Login: **Enabled**) and give it a password of your choice, letters and digits only (`;` `{` `}` `=` break the connection files). Then **restart the SQL Server service** (right-click the server in SQL Server Management Studio → Restart): the login mode only changes after a restart.
3. Tell the servers that password: run `set_db_password.ps1` in this folder (right-click → "Run with PowerShell", or `powershell -ExecutionPolicy Bypass -File set_db_password.ps1`) and type the `sa` password. It writes it into the servers' database connection files (`*.dsn`), which ship with the placeholder `CHANGE_ME`.
4. Restore the four databases from the `database` folder. In an administrator PowerShell, set `$d` to the `database` folder of wherever you put the game. The `MOVE` lines put the files in SQL Server 2025's default data folder; check yours under `C:\Program Files\Microsoft SQL Server\`.

```powershell
$d = 'D:\Games\TikTakToe-1972-colorized-\database'   # your game folder + \database
$data = 'C:\Program Files\Microsoft SQL Server\MSSQL17.SQLEXPRESS\MSSQL\DATA'
foreach ($db in 'Account', 'ES_BILLING', 'Game01') {
  sqlcmd -S .\SQLEXPRESS -E -Q "RESTORE DATABASE [$db] FROM DISK = N'$d\$db.bak' WITH REPLACE, MOVE 'Main' TO N'$data\$db.mdf', MOVE 'Main_log' TO N'$data\${db}_log.ldf'"
}
sqlcmd -S .\SQLEXPRESS -E -Q "RESTORE DATABASE [Statistics] FROM DISK = N'$d\Statistics.bak' WITH REPLACE, MOVE 'Statistics' TO N'$data\Statistics.mdf', MOVE 'Statistics_log' TO N'$data\Statistics_log.ldf'"
```

5. Apply the database fixes made after these backups (safe to run again any time):

```powershell
powershell -ExecutionPolicy Bypass -File run_db_updates.ps1
```

The SQL Server service must be running whenever you play. It starts with Windows by default.

## 5. Your account

The databases start empty except for one account, **`player`**, with no characters. The game logs into it automatically (`client\data\autologin.txt`); you go straight to character creation. The account starts with 0 K-Ching.

## 6. Playing

| File | What it does |
|---|---|
| `start_game.bat` | Starts the five servers if they are not running, then the game. **Use this one.** |
| `start_client.bat` | Starts only the game (servers already running) |
| `start_servers.bat` / `stop_servers.bat` | Start / stop the five servers |

- The first server start takes about a minute, because the GameServer loads all item and dungeon scripts. The servers run in hidden windows.
- Windows Firewall may ask about the servers the first time. They only listen locally (ports 9100–9500), so "private networks" is enough.
- Stop the servers with `stop_servers.bat` when you are done; closing the game alone leaves them running.

## 7. What is in this folder

| Folder | Contents |
|---|---|
| `client\data` | The game client: `x64\x2.exe` (game), `data*.kom` (game data), `music` |
| `JP_TW_EU_CN_US\Trunk\KncWX2Server` | The five servers (Center, Login, Channel, Global, Game) with their scripts and resources |
| `database` | Backups of the four databases (Account, ES_BILLING, Game01, Statistics) |
| `tools_local\build` | `servers.ps1` and `start_servers_direct.ps1`, used by the `.bat` files |

## 8. Troubleshooting

| Symptom | Likely cause |
|---|---|
| The game says it cannot connect / login fails | Servers not running (run `start_game.bat` again), or SQL Server not running |
| Servers close right after starting (with both Visual C++ Redistributables installed) | `set_db_password.ps1` was not run or got a different password than `sa` has, mixed-mode login is off, or a database was not restored |
| "d3dx9_43.dll was not found" | DirectX End-User Runtime (June 2010) is missing |
| "MSVCP140.dll / MFC140U.dll was not found", or the servers close right after starting | Visual C++ Redistributable missing: the client needs the x64 one, the servers the **x86** one - install both |
| RESTORE fails with "version" error | SQL Server older than 2025 |
| Creating a character fails ("no character data" / no response), mostly Laby, Lithia, Noah, Rose, Ain, Lu/Ciel | `run_db_updates.ps1` was not run (the newer characters had no starting items). Run it, then delete the half-made character at character select and create it again |
| The game hangs on start | A `data*.kom` file is missing or damaged; every file of `client\data` is needed |
