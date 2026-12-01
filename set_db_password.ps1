# set_db_password.ps1: writes YOUR SQL Server "sa" password into every server database connection file (.dsn).
# Run once after installing SQL Server:   powershell -ExecutionPolicy Bypass -File set_db_password.ps1
$pw = Read-Host "SQL Server sa password"
$n = 0
Get-ChildItem (Join-Path $PSScriptRoot "JP_TW_EU_CN_US\Trunk\KncWX2Server") -Recurse -Filter *.dsn | ForEach-Object {
    $t = [IO.File]::ReadAllText($_.FullName, [Text.Encoding]::Default)
    $u = [regex]::Replace($t, '(?im)^PWD\s*=.*$', 'PWD=' + $pw)
    if ($u -ne $t) { [IO.File]::WriteAllText($_.FullName, $u, [Text.Encoding]::Default); $n++ }
}
"password written into $n .dsn files"
