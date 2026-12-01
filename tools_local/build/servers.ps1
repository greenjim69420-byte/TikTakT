# Local Elsword servers in one command (2026-11-19).
#   servers.ps1 start     start all five, then hide their windows (they keep running)
#   servers.ps1 stop      stop all five (only ours: exes under KncWX2Server). Close the game first.
#   servers.ps1 restart
#   servers.ps1 status    which run, and their ports
#   servers.ps1 show      show the five server windows again (hide = hide them)
#   servers.ps1 log       ONE console: follows all five logs (newest log\log_*.htm of each), lines tagged by server
# Each server draws its own window (log + command box), so the windows are hidden after start rather than not created.
param([ValidateSet("start","stop","restart","status","show","hide","log")][string]$Cmd = "status")
$Root = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot "..\..\JP_TW_EU_CN_US\Trunk\KncWX2Server"))	# RELPATH 2026-12-01: works wherever the game folder is
$Names = "CenterServer","LoginServer","ChannelServer","GlobalServer","GameServer"
Add-Type -TypeDefinition @"
using System; using System.Collections.Generic; using System.Runtime.InteropServices;
public static class SrvWin {
  delegate bool EnumProc(IntPtr h, IntPtr l);
  [DllImport("user32.dll")] static extern bool EnumWindows(EnumProc f, IntPtr l);
  [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll")] static extern bool ShowWindow(IntPtr h, int cmd);
  [DllImport("user32.dll")] static extern IntPtr GetWindow(IntPtr h, uint cmd);
  public static int Set(int[] pids, int cmd) {
    var set = new HashSet<uint>(); foreach (int p in pids) set.Add((uint)p);
    int n = 0;
    EnumWindows((h, l) => { uint pid; GetWindowThreadProcessId(h, out pid);
      if (set.Contains(pid) && GetWindow(h, 4) == IntPtr.Zero) { ShowWindow(h, cmd); n++; } return true; }, IntPtr.Zero);
    return n;
  }
}
"@
# 2026-11-26: a server started from an elevated (admin) session has no readable Path for a normal session - it used to count as "not ours",
# so start_game.bat started a second set of servers. A server-named process without a readable path counts as ours now.
function Ours { Get-Process $Names -ErrorAction SilentlyContinue | Where-Object { $p = $null; try { $p = $_.Path } catch {}; (-not $p) -or ($p -like "$Root*") } }
function Windows([int]$c) { $ids = @(Ours | ForEach-Object { $_.Id }); if ($ids.Count) { [SrvWin]::Set([int[]]$ids, $c) } else { 0 } }
function Status {
    $r = @(Ours)
    if ($r.Count -eq 0) { "servers: none running"; return }
    $ids = @{}; $r | ForEach-Object { $ids[$_.Id] = $_.Name }
    "servers running: " + (($r | ForEach-Object Name | Sort-Object) -join ", ") + " ($($r.Count)/5)"
    Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue | Where-Object { $ids.ContainsKey([int]$_.OwningProcess) } |
        Sort-Object LocalPort | ForEach-Object { "  {0,-14} port {1}" -f $ids[[int]$_.OwningProcess], $_.LocalPort }
}
function Stop-All {
    $r = @(Ours)
    if ($r.Count -eq 0) { "servers: none running"; return }
    foreach ($n in ($Names[($Names.Count-1)..0])) { $r | Where-Object Name -eq $n | ForEach-Object { Stop-Process -Id $_.Id -Force; "stopped $n" } }
    Start-Sleep 2
}
function Start-All {
    if (@(Ours).Count -eq 5) { "servers already running" }
    else {
        if (@(Ours).Count) { Stop-All }
        # hide each window as soon as it appears, while the next server starts
        $job = Start-Job -ArgumentList $PSCommandPath -ScriptBlock { param($me) for ($i = 0; $i -lt 240; $i++) { & $me hide | Out-Null; Start-Sleep -Milliseconds 500 } }
        & "$PSScriptRoot\start_servers_direct.ps1" | Select-Object -Last 2
        Stop-Job $job -ErrorAction SilentlyContinue; Remove-Job $job -Force -ErrorAction SilentlyContinue
    }
    "hidden windows: $(Windows 0)   (servers.ps1 show = show them, servers.ps1 log = all logs in one console)"
    Status
}
function Follow-Logs {
    "Following the five server logs (Ctrl+C to stop). Newest log of each server:"
    # the logs are UTF-8 whose characters are Korean code-page bytes (double encoded): UTF-8 -> bytes -> cp949
    $utf8 = [System.Text.Encoding]::UTF8; $latin = [System.Text.Encoding]::GetEncoding(28591); $kr = [System.Text.Encoding]::GetEncoding(949)
    $files = @{}; $pos = @{}
    while ($true) {
        foreach ($n in $Names) {
            $f = Get-ChildItem "$Root\$n\log\log_*.htm" -ErrorAction SilentlyContinue | Sort-Object LastWriteTime | Select-Object -Last 1
            if ($null -eq $f) { continue }
            if ($files[$n] -ne $f.FullName) { $files[$n] = $f.FullName; $pos[$n] = [Math]::Max(0, $f.Length - 2000); "---- $n : $($f.Name)" }
            if ($f.Length -le $pos[$n]) { continue }
            try {
                $fs = [System.IO.File]::Open($f.FullName, 'Open', 'Read', 'ReadWrite')
                $fs.Seek($pos[$n], 'Begin') | Out-Null
                $buf = New-Object byte[] ($f.Length - $pos[$n]); $got = $fs.Read($buf, 0, $buf.Length); $fs.Close()
                $pos[$n] += $got
                $text = $kr.GetString($latin.GetBytes($utf8.GetString($buf, 0, $got)))
                foreach ($line in ($text -split "`r?`n")) {
                    $t = ($line -replace '<[^>]+>', '').Trim()
                    if ($t) { "{0,-8} {1}" -f ($n -replace 'Server', ''), $t }
                }
            } catch {}
        }
        Start-Sleep -Milliseconds 700
    }
}
switch ($Cmd) {
    "status"  { Status }
    "stop"    { Stop-All }
    "start"   { Start-All }
    "restart" { Stop-All; Start-All }
    "show"    { "shown: $(Windows 5)" }
    "hide"    { "hidden: $(Windows 0)" }
    "log"     { Follow-Logs }
}
