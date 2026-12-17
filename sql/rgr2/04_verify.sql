/* Проверки должны завершаться без ошибок; таблица ниже: не менее 10 строк. */
USE Doc_circulation_db;
GO
SET NOCOUNT ON;
DECLARE @counts TABLE (TableName nvarchar(128), RecordCount bigint);
INSERT INTO @counts
SELECT N'Department', COUNT_BIG(*) FROM dbo.[Department]
UNION ALL
SELECT N'JobPosition', COUNT_BIG(*) FROM dbo.[JobPosition]
UNION ALL
SELECT N'Role', COUNT_BIG(*) FROM dbo.[Role]
UNION ALL
SELECT N'Employee', COUNT_BIG(*) FROM dbo.[Employee]
UNION ALL
SELECT N'EmployeeRoles', COUNT_BIG(*) FROM dbo.[EmployeeRoles]
UNION ALL
SELECT N'Customer', COUNT_BIG(*) FROM dbo.[Customer]
UNION ALL
SELECT N'Project', COUNT_BIG(*) FROM dbo.[Project]
UNION ALL
SELECT N'TC_Task', COUNT_BIG(*) FROM dbo.[TC_Task];
SELECT * FROM @counts ORDER BY TableName;
IF EXISTS (SELECT 1 FROM @counts WHERE RecordCount < 10)
    THROW 51001, 'Each table must contain at least 10 rows.', 1;
IF (SELECT COUNT(*) FROM sys.foreign_keys WHERE parent_object_id IN
    (OBJECT_ID('dbo.Employee'), OBJECT_ID('dbo.EmployeeRoles'), OBJECT_ID('dbo.Customer'), OBJECT_ID('dbo.Project'), OBJECT_ID('dbo.TC_Task'))) <> 8
    THROW 51002, 'Expected eight foreign keys.', 1;
IF EXISTS (SELECT 1 FROM sys.foreign_keys WHERE is_disabled = 1 OR is_not_trusted = 1)
    THROW 51003, 'A foreign key is disabled or not trusted.', 1;
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE is_disabled = 1 OR is_not_trusted = 1)
    THROW 51004, 'A CHECK constraint is disabled or not trusted.', 1;
DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS;
SELECT fk.name, OBJECT_NAME(fk.parent_object_id) AS ChildTable,
       OBJECT_NAME(fk.referenced_object_id) AS ParentTable
FROM sys.foreign_keys fk ORDER BY fk.name;
SELECT t.ID, t.Name AS TaskName, p.Name AS ProjectName,
       e.LastName + N' ' + e.FirstName AS EmployeeName, d.Name AS Department
FROM dbo.TC_Task t
JOIN dbo.Project p ON p.ID = t.ProjectID
JOIN dbo.Employee e ON e.ID = t.EmployeeID
JOIN dbo.Department d ON d.ID = e.DepartmentID ORDER BY t.ID;
PRINT N'PASS: 8 tables, >= 10 rows each, 8 enabled trusted foreign keys.';
GO
