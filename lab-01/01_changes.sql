/* Пункты 5–7. Все изменения только в отдельной учебной БД.
   Повторное выполнение не добавляет дубликатов и не переименовывает повторно. */
USE Doc_circulation_lab1;
GO
SET XACT_ABORT ON;
BEGIN TRANSACTION;
PRINT N'5. Переименовать TC_Task в DocumentTask — задачи обработки документов.';
IF OBJECT_ID(N'dbo.DocumentTask', N'U') IS NULL
    EXEC sys.sp_rename N'dbo.TC_Task', N'DocumentTask', N'OBJECT';
GO
PRINT N'7. Добавить плановую трудоёмкость задачи в часах и именованный CHECK.';
IF COL_LENGTH(N'dbo.DocumentTask', N'PlannedHours') IS NULL
BEGIN
    ALTER TABLE dbo.DocumentTask ADD PlannedHours decimal(6,2) NOT NULL
        CONSTRAINT DF_DocumentTask_PlannedHours DEFAULT (8) WITH VALUES;
    -- Динамический SQL компилируется после добавления нового столбца.
    EXEC(N'UPDATE dbo.DocumentTask SET PlannedHours = 4 + (ID % 3) * 4;');
END;
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = N'CK_DocumentTask_PlannedHours')
    ALTER TABLE dbo.DocumentTask WITH CHECK ADD CONSTRAINT CK_DocumentTask_PlannedHours
        CHECK (PlannedHours > 0 AND PlannedHours <= 200);
GO
PRINT N'6. Добавить две записи в каждую из восьми таблиц, начиная с родителей.';
INSERT dbo.Department (DeptCode, Name)
SELECT DeptCode, Name FROM (VALUES ('D11', N'Делопроизводство'), ('D12', N'Юридический отдел')) s(DeptCode, Name)
WHERE NOT EXISTS (SELECT 1 FROM dbo.Department d WHERE d.DeptCode = s.DeptCode);
INSERT dbo.JobPosition (ID, Name)
SELECT ID, Name FROM (VALUES (11, N'Делопроизводитель'), (12, N'Юрист')) s(ID, Name)
WHERE NOT EXISTS (SELECT 1 FROM dbo.JobPosition d WHERE d.ID = s.ID);
INSERT dbo.[Role] (ID, Name)
SELECT ID, Name FROM (VALUES (11, N'Контролёр документов'), (12, N'Правовой эксперт')) s(ID, Name)
WHERE NOT EXISTS (SELECT 1 FROM dbo.[Role] d WHERE d.ID = s.ID);
-- Оба новых сотрудника в отделе разработки: для нетривиальных групп GROUP BY.
INSERT dbo.Employee (ID, FirstName, LastName, DepartmentID, JobPositionID, DomainLogin, Email, Active)
SELECT s.ID, s.FirstName, s.LastName, d.ID, s.ID, s.Login, s.Email, s.Active
FROM (VALUES (11, N'Никита', N'Павлов', 'user11', 'user11@company.test', 1),
             (12, N'Алёна', N'Белова', 'user12', 'user12@company.test', 0)) s(ID, FirstName, LastName, Login, Email, Active)
JOIN dbo.Department d ON d.DeptCode = 'D01'
WHERE NOT EXISTS (SELECT 1 FROM dbo.Employee e WHERE e.ID = s.ID);
INSERT dbo.EmployeeRoles (EmployeeID, RoleID)
SELECT ID, ID FROM (VALUES (11), (12)) s(ID)
WHERE NOT EXISTS (SELECT 1 FROM dbo.EmployeeRoles e WHERE e.EmployeeID = s.ID AND e.RoleID = s.ID);
INSERT dbo.Customer (ID, Name, LocalCustomerRepID)
SELECT ID, Name, ID FROM (VALUES (11, N'Компания Альфа'), (12, N'Компания Бета')) s(ID, Name)
WHERE NOT EXISTS (SELECT 1 FROM dbo.Customer c WHERE c.ID = s.ID);
INSERT dbo.Project (ID, Name, CustomerID, StartDate, EndDate)
SELECT ID, Name, ID, CAST('20261203' AS date), NULL
FROM (VALUES (11, N'Электронный архив'), (12, N'Согласование договоров')) s(ID, Name)
WHERE NOT EXISTS (SELECT 1 FROM dbo.Project p WHERE p.ID = s.ID);
INSERT dbo.DocumentTask (ID, Name, ProjectID, EmployeeID, StartDate, EndDate, PlannedHours)
SELECT ID, Name, 1, ID, CAST('20261205' AS date), EndDate, Hours
FROM (VALUES (11, N'Согласовать договор поставки', CAST('20261215' AS date), 12.0),
             (12, N'Проверить реквизиты договора', CAST(NULL AS date), 4.0)) s(ID, Name, EndDate, Hours)
WHERE NOT EXISTS (SELECT 1 FROM dbo.DocumentTask t WHERE t.ID = s.ID);
COMMIT;
GO
