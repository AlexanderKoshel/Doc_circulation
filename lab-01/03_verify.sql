/* Проверки демонстрационного набора, включая фактический результат PIVOT. */
USE Doc_circulation_lab1;
GO
SET NOCOUNT ON;
DECLARE @counts TABLE (TableName nvarchar(128), RecordCount bigint);
INSERT @counts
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
SELECT N'DocumentTask', COUNT_BIG(*) FROM dbo.[DocumentTask];
SELECT * FROM @counts ORDER BY TableName;
IF EXISTS (SELECT 1 FROM @counts WHERE RecordCount <> 12)
    THROW 51200, 'Expected exactly 12 rows in each of 8 demo tables.', 1;
IF OBJECT_ID(N'dbo.TC_Task', N'U') IS NOT NULL OR OBJECT_ID(N'dbo.DocumentTask', N'U') IS NULL
    THROW 51201, 'Table rename failed.', 1;
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = N'CK_DocumentTask_PlannedHours' AND is_disabled = 0 AND is_not_trusted = 0)
    THROW 51202, 'Named CHECK missing or disabled.', 1;
IF (SELECT COUNT(*) FROM sys.foreign_keys WHERE is_disabled = 0 AND is_not_trusted = 0) <> 8
    THROW 51203, 'Expected 8 trusted enabled foreign keys.', 1;
IF (SELECT SUM(PlannedHours) FROM dbo.DocumentTask) <> 96
    OR (SELECT AVG(PlannedHours) FROM dbo.DocumentTask) <> 8
    OR (SELECT MIN(PlannedHours) FROM dbo.DocumentTask) <> 4
    OR (SELECT MAX(PlannedHours) FROM dbo.DocumentTask) <> 12
    THROW 51204, 'Aggregate results differ from the demo dataset.', 1;
IF (SELECT COUNT(*) FROM (SELECT TOP (30) PERCENT ID FROM dbo.DocumentTask ORDER BY ID) s) <> 4
    THROW 51205, 'TOP 30 PERCENT expected 4 rows.', 1;
IF (SELECT COUNT(*) FROM (SELECT TOP (5) ID FROM dbo.DocumentTask ORDER BY ID) s) <> 5
    THROW 51206, 'TOP 5 expected 5 rows.', 1;
DECLARE @page TABLE (ID int);
INSERT @page SELECT ID FROM dbo.DocumentTask ORDER BY ID DESC OFFSET 3 ROWS FETCH NEXT 4 ROWS ONLY;
IF (SELECT COUNT(*) FROM @page) <> 4 OR EXISTS (SELECT ID FROM @page EXCEPT SELECT ID FROM (VALUES (9),(8),(7),(6)) v(ID))
    THROW 51207, 'OFFSET expected IDs 9, 8, 7, 6.', 1;
SELECT ProjectID, [0], [1] INTO #PivotCheck
FROM (SELECT t.ProjectID, e.Active, t.PlannedHours FROM dbo.DocumentTask t
JOIN dbo.Employee e ON e.ID = t.EmployeeID) s
PIVOT (SUM(PlannedHours) FOR Active IN ([0],[1])) p;
IF NOT EXISTS (SELECT 1 FROM #PivotCheck WHERE ProjectID = 1 AND [0] = 4 AND [1] = 20)
    THROW 51208, 'PIVOT project 1 expected inactive=4, active=20.', 1;
SELECT ProjectID, Activity, Hours INTO #UnpivotCheck FROM #PivotCheck
UNPIVOT (Hours FOR Activity IN ([0],[1])) u;
IF (SELECT SUM(Hours) FROM #UnpivotCheck) <> 96
    THROW 51209, 'UNPIVOT must preserve total 96 hours.', 1;
DROP TABLE #UnpivotCheck;
DROP TABLE #PivotCheck;
DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS;
PRINT N'PASS: LAB1, 8 tables x 12 rows, aggregates 96/12/4/8/12, PIVOT and UNPIVOT verified.';
GO
