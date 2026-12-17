/* Файл на стороне СЕРВЕРА, в каталоге данных. Уникальное имя без перезаписи.
   run.ps1 копирует его в reports/rgr2/artifacts при работе с LocalDB. */
USE master;
GO
DECLARE @path nvarchar(4000) = CONVERT(nvarchar(4000), SERVERPROPERTY('InstanceDefaultDataPath'));
DECLARE @file nvarchar(4000) = @path + N'Doc_circulation_db_' + REPLACE(CONVERT(nvarchar(36), NEWID()), N'-', N'') + N'.bak';
BACKUP DATABASE Doc_circulation_db TO DISK = @file WITH COPY_ONLY, CHECKSUM;
RESTORE VERIFYONLY FROM DISK = @file WITH CHECKSUM;
SELECT @file AS BackupFile;
GO
