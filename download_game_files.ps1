# download_game_files.ps1: downloads the big game files (too large for the repository) from this repository's Release
# "game-files" and puts each one in its place. Needs the GitHub CLI, logged in with an account that can see this repository:
#   winget install --id GitHub.cli        then        gh auth login
# Run from this folder:   powershell -ExecutionPolicy Bypass -File download_game_files.ps1
# Safe to run again: files that are already there with the right size are skipped.
$ErrorActionPreference = 'Stop'
$Repo = 'jleeios16/TikTakToe-1972-colorized-'; $Tag = 'game-files'
$gh = (Get-Command gh -ErrorAction SilentlyContinue).Source
if (-not $gh) { $gh = @("$env:ProgramFiles\GitHub CLI\gh.exe", "$env:LOCALAPPDATA\Programs\GitHub CLI\gh.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1 }
if (-not $gh) { throw 'GitHub CLI not found. Install it: winget install --id GitHub.cli   then: gh auth login' }
$root = $PSScriptRoot
# where each release file goes (everything not listed here goes to client\data)
$place = @{ 'server_data036.kom' = 'JP_TW_EU_CN_US\Trunk\KncWX2Server\ServerResource\data036.kom'
            'Item.lua'           = 'JP_TW_EU_CN_US\Trunk\KncWX2Server\ClientScript\Major\Item.lua' }
$list = Get-Content (Join-Path $root 'game_files.txt') | Where-Object { $_ -and -not $_.StartsWith('#') } | ForEach-Object { $a = $_ -split '\t'; [pscustomobject]@{ Name = $a[0]; Size = [int64]$a[1] } }
$n = 0
foreach ($f in $list) {
    $dest = if ($place.ContainsKey($f.Name)) { Join-Path $root $place[$f.Name] } else { Join-Path $root "client\data\$($f.Name)" }
    if ((Test-Path $dest) -and (Get-Item $dest).Length -eq $f.Size) { continue }
    $n++; "[{0}/{1}] {2} ({3:N0} MB)" -f $n, $list.Count, $f.Name, ($f.Size / 1MB)
    $tmp = Join-Path $root '_download'; New-Item -ItemType Directory -Force $tmp | Out-Null
    $ErrorActionPreference = 'Continue'	# gh prints progress on stderr; the exit code says whether it worked
    & $gh release download $Tag -R $Repo -p $f.Name -D $tmp --clobber
    $rc = $LASTEXITCODE; $ErrorActionPreference = 'Stop'
    if ($rc) { throw "download failed: $($f.Name)" }
    $got = Join-Path $tmp $f.Name
    if ((Get-Item $got).Length -ne $f.Size) { throw "wrong size: $($f.Name)" }
    New-Item -ItemType Directory -Force (Split-Path $dest) | Out-Null
    Move-Item $got $dest -Force
}
if (Test-Path (Join-Path $root '_download')) { Remove-Item (Join-Path $root '_download') -Recurse -Force }
"done: $n downloaded, $($list.Count - $n) were already in place"
