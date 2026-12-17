/* 10 демонстрационных записей в каждую таблицу. Родители перед потомками.
   Повторный запуск добавляет отсутствующие ключи, не перезаписывая данные. */

USE Doc_circulation_db;
GO
SET XACT_ABORT ON;
BEGIN TRANSACTION;

INSERT INTO dbo.[Department] (DeptCode, Name)
SELECT DeptCode, Name FROM (VALUES
    ('D01', N'Разработка'),
    ('D02', N'Тестирование'),
    ('D03', N'Аналитика'),
    ('D04', N'Поддержка'),
    ('D05', N'Внедрение'),
    ('D06', N'Безопасность'),
    ('D07', N'Инфраструктура'),
    ('D08', N'Дизайн'),
    ('D09', N'Продажи'),
    ('D10', N'Управление')
) AS src (DeptCode, Name)
WHERE NOT EXISTS (SELECT 1 FROM dbo.[Department] AS dst WHERE dst.DeptCode = src.DeptCode);


INSERT INTO dbo.[JobPosition] (ID, Name)
SELECT ID, Name FROM (VALUES
    (1, N'Разработчик'),
    (2, N'Тестировщик'),
    (3, N'Аналитик'),
    (4, N'Специалист поддержки'),
    (5, N'Инженер внедрения'),
    (6, N'Специалист ИБ'),
    (7, N'Системный администратор'),
    (8, N'Дизайнер'),
    (9, N'Менеджер продаж'),
    (10, N'Руководитель')
) AS src (ID, Name)
WHERE NOT EXISTS (SELECT 1 FROM dbo.[JobPosition] AS dst WHERE dst.ID = src.ID);


INSERT INTO dbo.[Role] (ID, Name)
SELECT ID, Name FROM (VALUES
    (1, N'Автор'),
    (2, N'Согласующий'),
    (3, N'Утверждающий'),
    (4, N'Наблюдатель'),
    (5, N'Регистратор'),
    (6, N'Администратор'),
    (7, N'Архивариус'),
    (8, N'Аудитор'),
    (9, N'Координатор'),
    (10, N'Исполнитель')
) AS src (ID, Name)
WHERE NOT EXISTS (SELECT 1 FROM dbo.[Role] AS dst WHERE dst.ID = src.ID);


INSERT INTO dbo.Employee (ID, FirstName, LastName, DepartmentID, JobPositionID, DomainLogin, Email)
SELECT 1, N'Иван', N'Иванов', ID, 1, 'user01', 'user01@company.test'
FROM dbo.Department WHERE DeptCode = 'D01' AND NOT EXISTS (SELECT 1 FROM dbo.Employee WHERE ID = 1);

INSERT INTO dbo.Employee (ID, FirstName, LastName, DepartmentID, JobPositionID, DomainLogin, Email)
SELECT 2, N'Анна', N'Петрова', ID, 2, 'user02', 'user02@company.test'
FROM dbo.Department WHERE DeptCode = 'D02' AND NOT EXISTS (SELECT 1 FROM dbo.Employee WHERE ID = 2);

INSERT INTO dbo.Employee (ID, FirstName, LastName, DepartmentID, JobPositionID, DomainLogin, Email)
SELECT 3, N'Павел', N'Сидоров', ID, 3, 'user03', 'user03@company.test'
FROM dbo.Department WHERE DeptCode = 'D03' AND NOT EXISTS (SELECT 1 FROM dbo.Employee WHERE ID = 3);

INSERT INTO dbo.Employee (ID, FirstName, LastName, DepartmentID, JobPositionID, DomainLogin, Email)
SELECT 4, N'Мария', N'Козлова', ID, 4, 'user04', 'user04@company.test'
FROM dbo.Department WHERE DeptCode = 'D04' AND NOT EXISTS (SELECT 1 FROM dbo.Employee WHERE ID = 4);

INSERT INTO dbo.Employee (ID, FirstName, LastName, DepartmentID, JobPositionID, DomainLogin, Email)
SELECT 5, N'Олег', N'Смирнов', ID, 5, 'user05', 'user05@company.test'
FROM dbo.Department WHERE DeptCode = 'D05' AND NOT EXISTS (SELECT 1 FROM dbo.Employee WHERE ID = 5);

INSERT INTO dbo.Employee (ID, FirstName, LastName, DepartmentID, JobPositionID, DomainLogin, Email)
SELECT 6, N'Елена', N'Новикова', ID, 6, 'user06', 'user06@company.test'
FROM dbo.Department WHERE DeptCode = 'D06' AND NOT EXISTS (SELECT 1 FROM dbo.Employee WHERE ID = 6);

INSERT INTO dbo.Employee (ID, FirstName, LastName, DepartmentID, JobPositionID, DomainLogin, Email)
SELECT 7, N'Денис', N'Морозов', ID, 7, 'user07', 'user07@company.test'
FROM dbo.Department WHERE DeptCode = 'D07' AND NOT EXISTS (SELECT 1 FROM dbo.Employee WHERE ID = 7);

INSERT INTO dbo.Employee (ID, FirstName, LastName, DepartmentID, JobPositionID, DomainLogin, Email)
SELECT 8, N'Ольга', N'Волкова', ID, 8, 'user08', 'user08@company.test'
FROM dbo.Department WHERE DeptCode = 'D08' AND NOT EXISTS (SELECT 1 FROM dbo.Employee WHERE ID = 8);

INSERT INTO dbo.Employee (ID, FirstName, LastName, DepartmentID, JobPositionID, DomainLogin, Email)
SELECT 9, N'Артём', N'Соколов', ID, 9, 'user09', 'user09@company.test'
FROM dbo.Department WHERE DeptCode = 'D09' AND NOT EXISTS (SELECT 1 FROM dbo.Employee WHERE ID = 9);

INSERT INTO dbo.Employee (ID, FirstName, LastName, DepartmentID, JobPositionID, DomainLogin, Email)
SELECT 10, N'Ирина', N'Орлова', ID, 10, 'user10', 'user10@company.test'
FROM dbo.Department WHERE DeptCode = 'D10' AND NOT EXISTS (SELECT 1 FROM dbo.Employee WHERE ID = 10);

INSERT INTO dbo.EmployeeRoles (EmployeeID, RoleID)
SELECT ID, ID FROM dbo.Employee e WHERE ID BETWEEN 1 AND 10
AND NOT EXISTS (SELECT 1 FROM dbo.EmployeeRoles r WHERE r.EmployeeID = e.ID AND r.RoleID = e.ID);

INSERT INTO dbo.[Customer] (ID, Name, LocalCustomerRepID)
SELECT ID, Name, LocalCustomerRepID FROM (VALUES
    (1, N'Заказчик 01', 1),
    (2, N'Заказчик 02', 2),
    (3, N'Заказчик 03', 3),
    (4, N'Заказчик 04', 4),
    (5, N'Заказчик 05', 5),
    (6, N'Заказчик 06', 6),
    (7, N'Заказчик 07', 7),
    (8, N'Заказчик 08', 8),
    (9, N'Заказчик 09', 9),
    (10, N'Заказчик 10', 10)
) AS src (ID, Name, LocalCustomerRepID)
WHERE NOT EXISTS (SELECT 1 FROM dbo.[Customer] AS dst WHERE dst.ID = src.ID);


INSERT INTO dbo.[Project] (ID, Name, CustomerID, StartDate, EndDate)
SELECT ID, Name, CustomerID, StartDate, EndDate FROM (VALUES
    (1, N'Внедрение документооборота 01', 1, CAST('20261201' AS date), NULL),
    (2, N'Внедрение документооборота 02', 2, CAST('20261201' AS date), NULL),
    (3, N'Внедрение документооборота 03', 3, CAST('20261201' AS date), NULL),
    (4, N'Внедрение документооборота 04', 4, CAST('20261201' AS date), NULL),
    (5, N'Внедрение документооборота 05', 5, CAST('20261201' AS date), NULL),
    (6, N'Внедрение документооборота 06', 6, CAST('20261201' AS date), NULL),
    (7, N'Внедрение документооборота 07', 7, CAST('20261201' AS date), NULL),
    (8, N'Внедрение документооборота 08', 8, CAST('20261201' AS date), NULL),
    (9, N'Внедрение документооборота 09', 9, CAST('20261201' AS date), NULL),
    (10, N'Внедрение документооборота 10', 10, CAST('20261201' AS date), NULL)
) AS src (ID, Name, CustomerID, StartDate, EndDate)
WHERE NOT EXISTS (SELECT 1 FROM dbo.[Project] AS dst WHERE dst.ID = src.ID);


INSERT INTO dbo.[TC_Task] (ID, Name, ProjectID, EmployeeID, StartDate, EndDate)
SELECT ID, Name, ProjectID, EmployeeID, StartDate, EndDate FROM (VALUES
    (1, N'Подготовить требования', 1, 1, CAST('20261202' AS date), NULL),
    (2, N'Согласовать техническое задание', 2, 2, CAST('20261202' AS date), NULL),
    (3, N'Зарегистрировать договор', 3, 3, CAST('20261202' AS date), NULL),
    (4, N'Проверить акт', 4, 4, CAST('20261202' AS date), NULL),
    (5, N'Подготовить приказ', 5, 5, CAST('20261202' AS date), NULL),
    (6, N'Согласовать регламент', 6, 6, CAST('20261202' AS date), NULL),
    (7, N'Оформить заявку', 7, 7, CAST('20261202' AS date), NULL),
    (8, N'Проверить отчёт', 8, 8, CAST('20261202' AS date), NULL),
    (9, N'Передать документы в архив', 9, 9, CAST('20261202' AS date), NULL),
    (10, N'Утвердить план', 10, 10, CAST('20261202' AS date), NULL)
) AS src (ID, Name, ProjectID, EmployeeID, StartDate, EndDate)
WHERE NOT EXISTS (SELECT 1 FROM dbo.[TC_Task] AS dst WHERE dst.ID = src.ID);


COMMIT;
GO
