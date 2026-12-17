param([string]$Server = '(localdb)\MSSQLLocalDB')
$ErrorActionPreference = 'Stop'
# Decode sqlcmd UTF-8 output correctly in Windows PowerShell.
[Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false)
$OutputEncoding = [Console]::OutputEncoding
if (-not (Get-Command sqlcmd -ErrorAction SilentlyContinue)) {
    throw 'sqlcmd not found. Install SQL Server command-line tools.'
}
if ($Server -eq '(localdb)\MSSQLLocalDB') {
    & SqlLocalDB start MSSQLLocalDB
    if ($LASTEXITCODE -ne 0) { throw 'Cannot start LocalDB.' }
}
$artifacts = Join-Path $PSScriptRoot '../../reports/rgr2/artifacts'
New-Item -ItemType Directory -Force $artifacts | Out-Null
$artifacts = (Resolve-Path $artifacts).Path
$log = Join-Path $artifacts 'run.log'
Set-Content -LiteralPath $log -Value "Server: $Server`r`nStarted: $(Get-Date -Format o)" -Encoding UTF8
foreach ($file in @('01_create_database.sql','02_create_tables.sql','03_seed.sql','04_verify.sql','05_backup.sql')) {
    Write-Host "Running $file"
    # Windows PowerShell wraps native stderr as ErrorRecord; use sqlcmd exit code.
    try {
        $ErrorActionPreference = 'Continue'
        $result = & sqlcmd -S $Server -E -C -b -r 0 -l 20 -f i:65001,o:65001 -i (Join-Path $PSScriptRoot $file) 2>&1
        $exitCode = $LASTEXITCODE
    } finally { $ErrorActionPreference = 'Stop' }
    $result | Out-Host
    $result | Out-File -LiteralPath $log -Append -Encoding UTF8
    if ($exitCode -ne 0) { throw "SQL failed: $file. See $log" }
}
# LocalDB backup is on this PC and accessible to the current Windows user.
if ($Server -eq '(localdb)\MSSQLLocalDB') {
    $query = "SET NOCOUNT ON; SELECT TOP (1) bmf.physical_device_name FROM msdb.dbo.backupset bs JOIN msdb.dbo.backupmediafamily bmf ON bmf.media_set_id = bs.media_set_id WHERE bs.database_name = N'Doc_circulation_db' AND bs.type = 'D' AND bs.is_copy_only = 1 ORDER BY bs.backup_set_id DESC;"
    $source = & sqlcmd -S $Server -E -C -b -f i:65001,o:65001 -h -1 -W -Q $query
    if ($LASTEXITCODE -ne 0) { throw 'Cannot locate backup.' }
    $source = ($source | Out-String).Trim()
    if (-not (Test-Path -LiteralPath $source)) { throw "Backup not found: $source" }
    Copy-Item -LiteralPath $source -Destination $artifacts
}
Write-Host "Done. Log and backup: $artifacts"
