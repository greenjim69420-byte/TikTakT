# run_db_updates.ps1: applies every script in db_updates\ to your SQL Server databases, oldest first.
# Run it after restoring the databases, and again after every "git pull" (the scripts are safe to run more than once).
#   powershell -ExecutionPolicy Bypass -File run_db_updates.ps1
# Uses your Windows login (no password needed). Close the game first; the servers may keep running.
$ErrorActionPreference = 'Stop'
$dir = Join-Path $PSScriptRoot 'db_updates'
$files = Get-ChildItem $dir -Filter *.sql | Sort-Object Name
if (-not $files) { 'no database updates'; exit }
$cn = New-Object System.Data.SqlClient.SqlConnection 'Server=.\SQLEXPRESS;Database=master;Integrated Security=true'
$cn.Open()
foreach ($f in $files) {
    $sql = [IO.File]::ReadAllText($f.FullName)
    foreach ($batch in ([regex]::Split($sql, '(?im)^\s*GO\s*$') | Where-Object { $_.Trim() })) {
        $cmd = $cn.CreateCommand(); $cmd.CommandText = $batch; $cmd.CommandTimeout = 600
        [void]$cmd.ExecuteNonQuery()
    }
    "applied: $($f.Name)"
}
$cn.Close()
'database updates done'
