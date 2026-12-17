# Проверка 17.12.2026

Среда: Windows PowerShell, sqlcmd, SQL Server LocalDB 2025 17.0.1000.7,
сервер `(localdb)\MSSQLLocalDB`, Windows Authentication.

| Проверка | Результат |
|---|---|
| Первый полный запуск | run.ps1 завершён с кодом 0, создана Doc_circulation_lab1 |
| Чистая БД | Базовые SQL, 01_changes, 02_queries, 03_verify успешно выполнены в новой Lab1_check_ca2100534bec, затем проверочная БД удалена |
| Повторный запуск | Код 0, по 12 строк сохранилось, дублей нет |
| Именование | TC_Task отсутствует; DocumentTask существует |
| Новое поле | PlannedHours decimal(6,2) NOT NULL; DF и CK именованы |
| Число строк | Department, JobPosition, Role, Employee, EmployeeRoles, Customer, Project, DocumentTask: по 12, всего 96 |
| Связи | 8 FK включены и доверены, DBCC CHECKCONSTRAINTS не вывел нарушений |
| Запросы | Все блоки 3.1–3.9, 4.1–4.7, 8.1–8.5, 9.1–9.2, 10.1–10.2, 11.1–11.4, 12.1–12.2 завершены без SQL-ошибок |
| TOP/OFFSET | TOP 30%: 4 строки; TOP 5: 5 строк; позиции 4–7 при ID DESC: 9,8,7,6 |
| Агрегаты | SUM 96, MAX 12, MIN 4, AVG 8, COUNT 12 |
| PIVOT | Проект 1: неактивные сотрудники 4 часа, активные 20 часов |
| UNPIVOT | Сумма часов после обратного разворачивания — 96 |
| Отрицательная проверка | PlannedHours=0 отклонено CHECK (ошибка 547), транзакция откачена |
| Бэкап | COPY_ONLY CHECKSUM выполнен; RESTORE VERIFYONLY: The backup set on file 1 is valid; .bak скопирован в artifacts |
| UTF-8 | Повторный запуск начат с CP866; в UTF-8 логе сохранены русские пояснения и имена |
| Старая РГР2 | В Doc_circulation_db остаётся TC_Task с 10 строками; новая DocumentTask содержит 12 |
| Конфигурация | PowerShell Parser не нашёл ошибок, tasks.json разобран как JSON |
| Условие | SHA-256 копии PDF совпадает с исходным файлом Downloads |

Доказательства выполнения: `artifacts/run.log` и `artifacts/clean-check.log`.
Файлы artifacts и временные рабочие SQL исключены из Git.
Проверена команда задачи VS Code; нажатие Ctrl+Shift+B в интерфейсе не проверялось.

Ручная часть не выполнена: скриншоты SSMS, диаграмма SSMS и загрузка отчёта
на портал. Восстановление `.bak` в отдельную БД не выполнялось; VERIFYONLY
проверяет бэкап, но не является полноценным восстановлением.

## Исправление конфликта файлов 17.12.2026

01_create_database.sql теперь добавляет один GUID к физическим именам MDF/LDF
при создании БД. Логическое имя БД сохраняется. Существующие файлы не удаляются.
Создание новой БД и полный запуск лабораторной проверены на отдельном временном
LocalDB CodexFilenameCheck_c0e81548: код 0, PASS: LAB1 и успешный VERIFYONLY.
Стандартный MSSQLLocalDB во время проверки не удалось запустить; тестовый экземпляр
после проверки остановлен и удалён. Лог проверки: artifacts/filename-check.log.
