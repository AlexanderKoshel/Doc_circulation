param([string]$Server = '(localdb)\MSSQLLocalDB')
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false)
$OutputEncoding = [Console]::OutputEncoding
if (-not (Get-Command sqlcmd -ErrorAction SilentlyContinue)) { throw 'sqlcmd not found.' }
if ($Server -eq '(localdb)\MSSQLLocalDB') {
    & SqlLocalDB start MSSQLLocalDB
    if ($LASTEXITCODE -ne 0) { throw 'LocalDB start failed.' }
}
$artifacts = Join-Path $PSScriptRoot 'artifacts'
New-Item -ItemType Directory -Force $artifacts | Out-Null
$log = Join-Path $artifacts 'run.log'
Set-Content -LiteralPath $log -Value "Server: $Server`r`nStarted: $(Get-Date -Format o)" -Encoding UTF8
function Invoke-SqlFile([string]$Path) {
    Write-Host "Running $(Split-Path $Path -Leaf)"
    try {
        $ErrorActionPreference = 'Continue'
        $result = & sqlcmd -S $Server -E -C -b -r 0 -l 20 -f i:65001,o:65001 -i $Path 2>&1
        $sqlExitCode = $LASTEXITCODE
    } finally { $ErrorActionPreference = 'Stop' }
    $result | Out-Host
    $result | Out-File -LiteralPath $log -Append -Encoding UTF8
    if ($sqlExitCode -ne 0) { throw "SQL failed: $Path. See $log" }
}
# Reuse the reviewed RGR2 schema with a different database AND physical filenames.
# No database is dropped, detached or restored over an existing database.
$baseline = Join-Path $PSScriptRoot '../sql/rgr2'
$work = Join-Path $artifacts ('work_' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory $work | Out-Null
try {
    $ready = & sqlcmd -S $Server -E -C -b -h -1 -W -Q "SET NOCOUNT ON; SELECT CASE WHEN OBJECT_ID(N'Doc_circulation_lab1.dbo.DocumentTask', N'U') IS NOT NULL THEN 1 ELSE 0 END;"
    if ($LASTEXITCODE -ne 0) { throw 'Cannot inspect demo database.' }
    if (($ready | Out-String).Trim() -ne '1') {
        foreach ($name in @('01_create_database.sql','02_create_tables.sql','03_seed.sql')) {
            $content = [IO.File]::ReadAllText((Join-Path $baseline $name)).Replace('Doc_circulation_db','Doc_circulation_lab1')
            $temp = Join-Path $work $name
            [IO.File]::WriteAllText($temp, $content, [Text.UTF8Encoding]::new($true))
            Invoke-SqlFile $temp
        }
    }
    foreach ($name in @('01_changes.sql','02_queries.sql','03_verify.sql')) {
        Invoke-SqlFile (Join-Path $PSScriptRoot $name)
    }
    $content = [IO.File]::ReadAllText((Join-Path $baseline '05_backup.sql')).Replace('Doc_circulation_db','Doc_circulation_lab1')
    $backupScript = Join-Path $work '04_backup.sql'
    [IO.File]::WriteAllText($backupScript,$content,[Text.UTF8Encoding]::new($true))
    Invoke-SqlFile $backupScript
    if ($Server -eq '(localdb)\MSSQLLocalDB') {
        $query = "SET NOCOUNT ON; SELECT TOP(1) mf.physical_device_name FROM msdb.dbo.backupset b JOIN msdb.dbo.backupmediafamily mf ON mf.media_set_id = b.media_set_id WHERE b.database_name = N'Doc_circulation_lab1' AND b.type = 'D' AND b.is_copy_only = 1 ORDER BY b.backup_set_id DESC;"
        $source = & sqlcmd -S $Server -E -C -b -f i:65001,o:65001 -h -1 -W -Q $query
        if ($LASTEXITCODE -ne 0) { throw 'Cannot locate backup.' }
        Copy-Item -LiteralPath (($source | Out-String).Trim()) -Destination $artifacts
    }
} finally {
    # Delete only the uniquely named work directory created above under artifacts.
    $resolvedWork = [IO.Path]::GetFullPath($work)
    $expectedRoot = [IO.Path]::GetFullPath($artifacts) + [IO.Path]::DirectorySeparatorChar
    if (-not $resolvedWork.StartsWith($expectedRoot, [StringComparison]::OrdinalIgnoreCase)) { throw 'Unsafe temporary directory.' }
    Remove-Item -LiteralPath $resolvedWork -Recurse -Force
}
Write-Host "Done. LAB1 log and backup: $artifacts"
