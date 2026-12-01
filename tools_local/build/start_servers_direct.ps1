# Start the five Elsword servers the same way !Start.bat does (same order, waits and arguments,
# each from its own folder), but with a direct CreateProcess instead of "cmd start /min",
# which makes them crash on this PC. Then wait for GameServer and report processes, sockets
# and crashes. Changes no files or settings.
# 2026-11-19: the consoles start hidden (still real consoles, so the servers run as before); -Show = visible windows.
# Stop / status / restart: servers.ps1
param([string]$Root = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot "..\..\JP_TW_EU_CN_US\Trunk\KncWX2Server")), [switch]$Show)	# RELPATH 2026-12-01
$src = @"
using System; using System.Text; using System.Runtime.InteropServices;
public static class L3 {
  [StructLayout(LayoutKind.Sequential, CharSet=CharSet.Unicode)] public struct SI { public int cb; public string r, d, t; public int x,y,xs,ys,xc,yc,fa,fl; public short sw, cr2; public IntPtr r2, i, o, e; }
  [StructLayout(LayoutKind.Sequential)] public struct PI { public IntPtr hP, hT; public int pid, tid; }
  [DllImport("kernel32.dll", CharSet=CharSet.Unicode, SetLastError=true)] static extern bool CreateProcessW(string app, StringBuilder cmd, IntPtr pa, IntPtr ta, bool inh, int fl, IntPtr env, string cwd, ref SI si, out PI pi);
  public static int Start(string exe, string args, string cwd, bool hide) {
    var si = new SI(); si.cb = Marshal.SizeOf(typeof(SI)); PI pi;
    // hidden: CREATE_NO_WINDOW (a console with no window; Windows 11's terminal ignores SW_HIDE); else CREATE_NEW_CONSOLE
    int flags = hide ? 0x08000000 : 0x10;
    if (!CreateProcessW(exe, new StringBuilder("\"" + exe + "\" " + args), IntPtr.Zero, IntPtr.Zero, false, flags, IntPtr.Zero, cwd, ref si, out pi)) return -Marshal.GetLastWin32Error();
    return pi.pid;
  }
}
"@
Add-Type -TypeDefinition $src
$t0 = Get-Date
# each server is started once the previous one listens on its TCP port (+2 s settle), instead of the
# fixed 35/5/5/5 s waits of !Start.bat; the old wait is kept as the upper limit (backup: *.backup_20261116_fixedwaits)
$plan = @(@("CenterServer",9100,60), @("LoginServer",9200,30), @("ChannelServer",9400,30), @("GlobalServer",9500,30), @("GameServer",9300,180))
foreach ($p in $plan) {
    $name = $p[0]; $dir = Join-Path $Root $name
    $id = [L3]::Start((Join-Path $dir "$name.exe"), "US_SERVICE 0", $dir, (-not $Show))
    "{0}  started {1,-14} pid={2}" -f (Get-Date -Format HH:mm:ss), $name, $id
    $deadline = (Get-Date).AddSeconds($p[2])
    while ((Get-Date) -lt $deadline -and -not (Get-NetTCPConnection -State Listen -LocalPort $p[1] -ErrorAction SilentlyContinue)) {
        if (-not (Get-Process -Id $id -ErrorAction SilentlyContinue)) { "  $name exited!"; break }
        Start-Sleep -Milliseconds 500
    }
    "{0}  ready   {1,-14} ({2:N0} s since start)" -f (Get-Date -Format HH:mm:ss), $name, ((Get-Date) - $t0).TotalSeconds
    Start-Sleep 2
}
""
"time: $(Get-Date -Format HH:mm:ss)"
$ids = @{}; Get-Process CenterServer,LoginServer,ChannelServer,GlobalServer,GameServer -ErrorAction SilentlyContinue | % { $ids[$_.Id] = $_.Name }
"Running: " + (($ids.Values | Sort-Object) -join ", ")
"TCP listening:"; Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue | ? { $ids.ContainsKey([int]$_.OwningProcess) } | Sort-Object LocalPort | % { "  {0,-14} {1}:{2}" -f $ids[[int]$_.OwningProcess], $_.LocalAddress, $_.LocalPort }
"UDP bound:"; Get-NetUDPEndpoint -ErrorAction SilentlyContinue | ? { $ids.ContainsKey([int]$_.OwningProcess) } | Sort-Object LocalPort | % { "  {0,-14} {1}:{2}" -f $ids[[int]$_.OwningProcess], $_.LocalAddress, $_.LocalPort }
"Connections to non-local addresses:"; Get-NetTCPConnection -ErrorAction SilentlyContinue | ? { $ids.ContainsKey([int]$_.OwningProcess) -and $_.State -ne 'Listen' -and $_.RemoteAddress -notmatch '^(127\.|::1|0\.0\.0\.0|::)$|^127\.' } | % { "  {0} -> {1}:{2} {3}" -f $ids[[int]$_.OwningProcess], $_.RemoteAddress, $_.RemotePort, $_.State }
"Crashes since start:"; Get-WinEvent -FilterHashtable @{LogName='Application'; ProviderName='Application Error'; StartTime=$t0} -ErrorAction SilentlyContinue | % { "  {0} {1}" -f $_.TimeCreated.ToString("HH:mm:ss"), (($_.Message -split "`n" | ? { $_ -match 'Faulting application name|Exception code|Fault offset' }) -join ' ') }
