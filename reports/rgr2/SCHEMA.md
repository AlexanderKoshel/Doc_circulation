# Минимальная схема РГР2

Сокращение по просьбе пользователя: 8 из 96 таблиц исходного Markdown и Canvas.
Это учебное ядро учёта сотрудников, ролей, заказчиков, проектов и задач обработки
документов. Полный цикл хранения документов, версий и маршрутов не реализуется.
Из Employee исключены внешние компании, навыки, локации и дополнительные контакты;
из Project — расширенные классификаторы; из TC_Task — неразрешённый StatusID.
Названия отделов и должностей хранятся в отдельных справочниках. Полное имя
формируется в SELECT. Каждое неключевое поле зависит от ключа своей таблицы;
EmployeeRoles содержит только составной ключ, частичных зависимостей нет.
Уникальность имени заказчика/проекта — допущение этой учебной модели.

```mermaid
erDiagram
    Department ||--o{ Employee : DepartmentID
    JobPosition ||--o{ Employee : JobPositionID
    Employee ||--o{ EmployeeRoles : EmployeeID
    Role ||--o{ EmployeeRoles : RoleID
    Employee o|--o{ Customer : LocalCustomerRepID
    Customer ||--o{ Project : CustomerID
    Employee ||--o{ TC_Task : EmployeeID
    Project ||--o{ TC_Task : ProjectID
```

Это схема для чтения в Markdown; она не заменяет требуемую диаграмму SSMS.
В SSMS: сервер `(localdb)\MSSQLLocalDB`, Windows Authentication →
Databases → Doc_circulation_db → Database Diagrams → New Database Diagram.
При первом открытии согласиться на создание объектов поддержки диаграмм,
добавить 8 таблиц dbo, сохранить диаграмму `RGR2_minimal` и сделать скриншот.
После создания объектов поддержки SSMS может добавить служебную таблицу sysdiagrams;
требование 10 строк относится к восьми таблицам предметной области.
