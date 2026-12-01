# download_game_files.ps1: downloads the big game files (too large for the repository) from this repository's Release
# "game-files" and puts each one in its place. Needs the GitHub CLI, logged in with an account that can see this repository:
#   winget install --id GitHub.cli        then        gh auth login
# Run from this folder:   powershell -ExecutionPolicy Bypass -File download_game_files.ps1
# Safe to run again (also after "git pull" for updates): only files that are new or changed are downloaded.
# How it knows: game_files.txt lists every file with its SHA-256 fingerprint; _downloaded.txt remembers what is installed here.
$ErrorActionPreference = 'Stop'
$Repo = 'jleeios16/TikTakToe-1972-colorized-'; $Tag = 'game-files'
$gh = (Get-Command gh -ErrorAction SilentlyContinue).Source
if (-not $gh) { $gh = @("$env:ProgramFiles\GitHub CLI\gh.exe", "$env:LOCALAPPDATA\Programs\GitHub CLI\gh.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1 }
if (-not $gh) { throw 'GitHub CLI not found. Install it: winget install --id GitHub.cli   then: gh auth login' }
$root = $PSScriptRoot
# where each release file goes (everything not listed here goes to client\data); .zip files are unpacked there
$place = @{ 'server_data036.kom' = 'JP_TW_EU_CN_US\Trunk\KncWX2Server\ServerResource\data036.kom'
            'Item.lua.zip'       = 'JP_TW_EU_CN_US\Trunk\KncWX2Server\ClientScript\Major\Item.lua' }
$list = Get-Content (Join-Path $root 'game_files.txt') | Where-Object { $_ -and -not $_.StartsWith('#') } | ForEach-Object {
    $a = $_ -split '\t'; [pscustomobject]@{ Name = $a[0]; Size = [int64]$a[1]; Sha = $a[2]; Placed = [int64]$a[3]; PlacedSha = $(if ($a.Count -gt 4) { $a[4] } else { '' }) } }
$stateFile = Join-Path $root '_downloaded.txt'; $state = @{}
if (Test-Path $stateFile) { Get-Content $stateFile | ForEach-Object { $a = $_ -split '\t'; if ($a.Count -eq 2) { $state[$a[0]] = $a[1] } } }
function Save-State { $state.GetEnumerator() | Sort-Object Name | ForEach-Object { "$($_.Name)`t$($_.Value)" } | Set-Content $stateFile -Encoding ASCII }
$n = 0; $i = 0
foreach ($f in $list) {
    $i++
    $dest = if ($place.ContainsKey($f.Name)) { Join-Path $root $place[$f.Name] } else { Join-Path $root "client\data\$($f.Name)" }
    if ((Test-Path $dest) -and (Get-Item $dest).Length -eq $f.Placed -and $state[$f.Name] -eq $f.Sha) { continue }
    # placed by hand (e.g. extracted from the game files archive): accept it when its fingerprint matches, without downloading
    if ($f.PlacedSha -and -not $state.ContainsKey($f.Name) -and (Test-Path $dest) -and (Get-Item $dest).Length -eq $f.Placed -and
        (Get-FileHash $dest -Algorithm SHA256).Hash.ToLower() -eq $f.PlacedSha) { $state[$f.Name] = $f.Sha; Save-State; continue }
    $n++; "[{0}/{1}] {2} ({3:N0} MB)" -f $i, $list.Count, $f.Name, ($f.Size / 1MB)
    $tmp = Join-Path $root '_download'; New-Item -ItemType Directory -Force $tmp | Out-Null
    $ErrorActionPreference = 'Continue'	# gh prints progress on stderr; the exit code says whether it worked
    & $gh release download $Tag -R $Repo -p $f.Name -D $tmp --clobber
    $rc = $LASTEXITCODE; $ErrorActionPreference = 'Stop'
    if ($rc) { throw "download failed: $($f.Name)" }
    $got = Join-Path $tmp $f.Name
    if ((Get-FileHash $got -Algorithm SHA256).Hash.ToLower() -ne $f.Sha) { throw "damaged download (fingerprint differs): $($f.Name) - run the script again" }
    New-Item -ItemType Directory -Force (Split-Path $dest) | Out-Null
    if ($f.Name.EndsWith('.zip')) {
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        $x = Join-Path $tmp 'unzip'; if (Test-Path $x) { Remove-Item $x -Recurse -Force }
        [IO.Compression.ZipFile]::ExtractToDirectory($got, $x)
        Move-Item (Join-Path $x (Split-Path $dest -Leaf)) $dest -Force; Remove-Item $x -Recurse -Force; Remove-Item $got
    } else { Move-Item $got $dest -Force }
    $state[$f.Name] = $f.Sha; Save-State
}
if (Test-Path (Join-Path $root '_download')) { Remove-Item (Join-Path $root '_download') -Recurse -Force }
"done: $n downloaded, $($list.Count - $n) were already up to date"
