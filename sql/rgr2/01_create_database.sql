/* РГР2. Каталоги файлов определяются на стороне SQL Server: Windows или Linux.
   Существующая БД сохраняется. Выполнять вне пользовательской транзакции. */
USE master;
GO
IF DB_ID(N'Doc_circulation_db') IS NULL
BEGIN
    DECLARE @data nvarchar(4000) = CONVERT(nvarchar(4000), SERVERPROPERTY('InstanceDefaultDataPath'));
    DECLARE @log nvarchar(4000) = CONVERT(nvarchar(4000), SERVERPROPERTY('InstanceDefaultLogPath'));
    IF @data IS NULL OR @log IS NULL
        THROW 51000, 'SQL Server did not return default file directories.', 1;
    -- Unique physical names avoid collisions with files owned by another LocalDB instance.
    DECLARE @fileTag nvarchar(32) = REPLACE(CONVERT(nvarchar(36), NEWID()), N'-', N'');
    DECLARE @sql nvarchar(max) = N'CREATE DATABASE [Doc_circulation_db]
    ON PRIMARY (NAME = N''Doc_circulation_db_data'', FILENAME = N''' + REPLACE(@data, '''', '''''') + N'Doc_circulation_db_' + @fileTag + N'.mdf'',
        SIZE = 16MB, MAXSIZE = 256MB, FILEGROWTH = 8MB)
    LOG ON (NAME = N''Doc_circulation_db_log'', FILENAME = N''' + REPLACE(@log, '''', '''''') + N'Doc_circulation_db_' + @fileTag + N'_log.ldf'',
        SIZE = 8MB, MAXSIZE = 128MB, FILEGROWTH = 8MB);';
    EXEC sys.sp_executesql @sql;
END;
GO
SELECT name, type_desc, physical_name, size / 128.0 AS SizeMB,
       max_size / 128.0 AS MaxSizeMB, growth / 128.0 AS GrowthMB
FROM sys.master_files WHERE database_id = DB_ID(N'Doc_circulation_db');
GO
