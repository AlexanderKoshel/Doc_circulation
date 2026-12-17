/* Дополнение к РГР1-2, Лаб.1, УСРС1. Пункты 2–4 и 8–12.
   Предметная область — сотрудники, проекты и задачи обработки документов IT-компании.
   Каждый блок содержит смысл запроса и выводит результат для отчёта. */
USE Doc_circulation_lab1;
GO
SET NOCOUNT ON;
PRINT N'2. Структура восьми таблиц: поля, типы, обязательность.';
SELECT t.name AS TableName, c.column_id, c.name AS ColumnName, ty.name AS DataType,
       c.max_length AS MaxLengthBytes, c.precision, c.scale, c.is_nullable, c.is_identity
FROM sys.tables t JOIN sys.columns c ON c.object_id = t.object_id
JOIN sys.types ty ON ty.user_type_id = c.user_type_id
WHERE t.is_ms_shipped = 0 AND t.name <> 'sysdiagrams'
ORDER BY t.name, c.column_id;

PRINT N'3.1. Все записи каждой таблицы.';
SELECT * FROM dbo.Department ORDER BY ID;
SELECT * FROM dbo.JobPosition ORDER BY ID;
SELECT * FROM dbo.[Role] ORDER BY ID;
SELECT * FROM dbo.Employee ORDER BY ID;
SELECT * FROM dbo.EmployeeRoles ORDER BY EmployeeID, RoleID;
SELECT * FROM dbo.Customer ORDER BY ID;
SELECT * FROM dbo.Project ORDER BY ID;
SELECT * FROM dbo.DocumentTask ORDER BY ID;

PRINT N'3.2. Сотрудники по фамилии в алфавитном порядке.';
SELECT ID, LastName, FirstName FROM dbo.Employee
ORDER BY LastName COLLATE Cyrillic_General_100_CI_AS ASC, ID ASC;

PRINT N'3.3. Сотрудники: фамилия и имя в обратном алфавитном порядке.';
SELECT ID, LastName, FirstName FROM dbo.Employee
ORDER BY LastName COLLATE Cyrillic_General_100_CI_AS DESC,
         FirstName COLLATE Cyrillic_General_100_CI_AS DESC, ID DESC;

PRINT N'3.4. Вычисляемое полное имя, DISTINCT удаляет повторяющиеся значения результата.';
SELECT DISTINCT LastName + N' ' + FirstName AS FullName FROM dbo.Employee
ORDER BY FullName;

PRINT N'3.5. Первые 30 процентов задач по ID: 4 строки из 12 (округление вверх).';
SELECT TOP (30) PERCENT ID, Name FROM dbo.DocumentTask ORDER BY ID;

PRINT N'3.6. Первые 5 задач по ID.';
SELECT TOP (5) ID, Name FROM dbo.DocumentTask ORDER BY ID;

PRINT N'3.7. Строки 4–7 при сортировке задач по ID убыванию: ID 9, 8, 7, 6.';
SELECT ID, Name FROM dbo.DocumentTask ORDER BY ID DESC OFFSET 3 ROWS FETCH NEXT 4 ROWS ONLY;

PRINT N'3.8. Порядок приоритета: незавершённые задачи, затем длительность и плановые часы.';
SELECT ID, Name, EndDate, PlannedHours FROM dbo.DocumentTask
ORDER BY CASE WHEN EndDate IS NULL THEN 100 ELSE 0 END
       + DATEDIFF(day, StartDate, COALESCE(EndDate, CAST('20261217' AS date))) * PlannedHours DESC, ID;

PRINT N'3.9. SELECT INTO: временная выборка открытых задач для рабочего списка.';
DROP TABLE IF EXISTS #OpenTasks;
SELECT ID, Name, ProjectID, PlannedHours INTO #OpenTasks FROM dbo.DocumentTask WHERE EndDate IS NULL;
SELECT * FROM #OpenTasks ORDER BY ID;
DROP TABLE #OpenTasks;

PRINT N'4.1. Активные сотрудники (оператор =).';
SELECT ID, LastName, Active FROM dbo.Employee WHERE Active = 1 ORDER BY ID;
PRINT N'4.2. Задачи с трудоёмкостью выше 8 часов (оператор >).';
SELECT ID, Name, PlannedHours FROM dbo.DocumentTask WHERE PlannedHours > 8 ORDER BY ID;
PRINT N'4.3. Открытые задачи не менее 8 часов (IS NULL, >=, AND).';
SELECT ID, Name, PlannedHours FROM dbo.DocumentTask WHERE EndDate IS NULL AND PlannedHours >= 8 ORDER BY ID;
PRINT N'4.4. Первые два проекта (OR).';
SELECT ID, Name FROM dbo.Project WHERE ID = 1 OR ID = 2 ORDER BY ID;
PRINT N'4.5. Неактивные сотрудники (NOT).';
SELECT ID, LastName FROM dbo.Employee WHERE NOT (Active = 1) ORDER BY ID;
PRINT N'4.6. Задачи начала декабря 2026 года (>=, <=, AND).';
SELECT ID, Name, StartDate FROM dbo.DocumentTask
WHERE StartDate >= '20261201' AND StartDate <= '20261205' ORDER BY ID;
PRINT N'4.7. Договоры вне диапазона 5–10 часов (LIKE, <, >, AND, OR со скобками).';
SELECT ID, Name, PlannedHours FROM dbo.DocumentTask
WHERE Name LIKE N'%договор%' AND (PlannedHours < 5 OR PlannedHours > 10) ORDER BY ID;

PRINT N'8.1. SUM: общий план работ в часах.';
SELECT SUM(PlannedHours) AS TotalHours FROM dbo.DocumentTask;
PRINT N'8.2. MAX: самая большая плановая трудоёмкость.';
SELECT MAX(PlannedHours) AS MaxHours FROM dbo.DocumentTask;
PRINT N'8.3. MIN: самая маленькая плановая трудоёмкость.';
SELECT MIN(PlannedHours) AS MinHours FROM dbo.DocumentTask;
PRINT N'8.4. AVG: средняя плановая трудоёмкость.';
SELECT AVG(PlannedHours) AS AverageHours FROM dbo.DocumentTask;
PRINT N'8.5. COUNT: общее количество задач.';
SELECT COUNT(*) AS TaskCount FROM dbo.DocumentTask;

PRINT N'9.1. GROUP BY: численность сотрудников по отделам, включая пустые отделы.';
SELECT d.ID, d.Name, COUNT(e.ID) AS EmployeeCount FROM dbo.Department d
LEFT JOIN dbo.Employee e ON e.DepartmentID = d.ID GROUP BY d.ID, d.Name ORDER BY d.ID;
PRINT N'9.2. GROUP BY: количество задач и плановые часы по проектам.';
SELECT ProjectID, COUNT(*) AS TaskCount, SUM(PlannedHours) AS TotalHours
FROM dbo.DocumentTask GROUP BY ProjectID ORDER BY ProjectID;

PRINT N'10.1. HAVING: отделы с двумя и более сотрудниками.';
SELECT d.ID, d.Name, COUNT(*) AS EmployeeCount FROM dbo.Employee e
JOIN dbo.Department d ON d.ID = e.DepartmentID
GROUP BY d.ID, d.Name HAVING COUNT(*) >= 2 ORDER BY d.ID;
PRINT N'10.2. HAVING: проекты с плановой трудоёмкостью свыше 12 часов.';
SELECT ProjectID, SUM(PlannedHours) AS TotalHours FROM dbo.DocumentTask
GROUP BY ProjectID HAVING SUM(PlannedHours) > 12 ORDER BY ProjectID;

PRINT N'11.1. ROLLUP: часы по проекту и исполнителю, итоги проекта и общий итог.';
SELECT ProjectID, EmployeeID, SUM(PlannedHours) AS Hours,
       GROUPING(ProjectID) AS IsAllProjects, GROUPING(EmployeeID) AS IsAllEmployees
FROM dbo.DocumentTask GROUP BY ROLLUP(ProjectID, EmployeeID) ORDER BY ProjectID, EmployeeID;
PRINT N'11.2. CUBE: все комбинации итогов по проекту и исполнителю.';
SELECT ProjectID, EmployeeID, SUM(PlannedHours) AS Hours,
       GROUPING(ProjectID) AS IsAllProjects, GROUPING(EmployeeID) AS IsAllEmployees
FROM dbo.DocumentTask GROUP BY CUBE(ProjectID, EmployeeID) ORDER BY ProjectID, EmployeeID;
PRINT N'11.3. GROUPING SETS: только итоги проектов, сотрудников и общий итог.';
SELECT ProjectID, EmployeeID, SUM(PlannedHours) AS Hours,
       GROUPING(ProjectID) AS IsAllProjects, GROUPING(EmployeeID) AS IsAllEmployees
FROM dbo.DocumentTask GROUP BY GROUPING SETS ((ProjectID), (EmployeeID), ()) ORDER BY ProjectID, EmployeeID;
PRINT N'11.4. OVER: часы проекта рядом с каждой задачей без сворачивания строк.';
SELECT ID, ProjectID, Name, PlannedHours,
       SUM(PlannedHours) OVER (PARTITION BY ProjectID) AS ProjectHours,
       ROW_NUMBER() OVER (PARTITION BY ProjectID ORDER BY ID) AS TaskNumber
FROM dbo.DocumentTask ORDER BY ProjectID, ID;

PRINT N'12.1. PIVOT: плановые часы проектов по активности исполнителя (0 / 1).';
DROP TABLE IF EXISTS #HoursPivot;
SELECT ProjectID, [0], [1] INTO #HoursPivot
FROM (SELECT t.ProjectID, e.Active, t.PlannedHours FROM dbo.DocumentTask t
      JOIN dbo.Employee e ON e.ID = t.EmployeeID) s
PIVOT (SUM(PlannedHours) FOR Active IN ([0], [1])) p;
SELECT ProjectID, [0] AS InactiveEmployeeHours, [1] AS ActiveEmployeeHours
FROM #HoursPivot ORDER BY ProjectID;
PRINT N'12.2. UNPIVOT: вернуть столбцы активности в строки с агрегированными часами.';
SELECT ProjectID, Activity, Hours FROM #HoursPivot
UNPIVOT (Hours FOR Activity IN ([0], [1])) u ORDER BY ProjectID, Activity;
-- UNPIVOT удаляет NULL и не восстанавливает отдельные исходные задачи после SUM.
DROP TABLE #HoursPivot;
PRINT N'PASS: all required query examples executed.';
GO
