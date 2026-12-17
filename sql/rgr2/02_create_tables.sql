/* Минимальное подмножество исходной модели. Имена ограничений заданы явно.
   Создание атомарно; повторный запуск готовой схемы ничего не удаляет. */
USE Doc_circulation_db;
GO
SET XACT_ABORT ON;
IF OBJECT_ID(N'dbo.Employee', N'U') IS NOT NULL
BEGIN
    PRINT N'Schema exists; creation skipped. Run 04_verify.sql.';
    RETURN;
END;
BEGIN TRANSACTION;
CREATE TABLE dbo.Department (
    ID int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Department PRIMARY KEY,
    DeptCode varchar(10) NOT NULL CONSTRAINT UQ_Department_Code UNIQUE,
    Name nvarchar(100) NOT NULL CONSTRAINT UQ_Department_Name UNIQUE,
    CONSTRAINT CK_Department_Name CHECK (LEN(LTRIM(RTRIM(Name))) > 0)
);
CREATE TABLE dbo.JobPosition (
    ID int NOT NULL CONSTRAINT PK_JobPosition PRIMARY KEY,
    Name nvarchar(100) NOT NULL CONSTRAINT UQ_JobPosition_Name UNIQUE
);
CREATE TABLE dbo.[Role] (
    ID int NOT NULL CONSTRAINT PK_Role PRIMARY KEY,
    Name nvarchar(100) NOT NULL CONSTRAINT UQ_Role_Name UNIQUE,
    Description nvarchar(300) NULL
);
CREATE TABLE dbo.Employee (
    ID int NOT NULL CONSTRAINT PK_Employee PRIMARY KEY,
    FirstName nvarchar(100) NOT NULL,
    LastName nvarchar(100) NOT NULL,
    DepartmentID int NOT NULL,
    JobPositionID int NOT NULL,
    DomainLogin varchar(100) NOT NULL CONSTRAINT UQ_Employee_Login UNIQUE,
    Email varchar(254) NOT NULL CONSTRAINT UQ_Employee_Email UNIQUE,
    Active bit NOT NULL CONSTRAINT DF_Employee_Active DEFAULT (1),
    Phone nvarchar(30) NULL,
    CONSTRAINT FK_Employee_Department FOREIGN KEY (DepartmentID) REFERENCES dbo.Department(ID),
    CONSTRAINT FK_Employee_JobPosition FOREIGN KEY (JobPositionID) REFERENCES dbo.JobPosition(ID),
    CONSTRAINT CK_Employee_Name CHECK (LEN(LTRIM(RTRIM(FirstName))) > 0 AND LEN(LTRIM(RTRIM(LastName))) > 0),
    CONSTRAINT CK_Employee_Email CHECK (Email LIKE '%_@_%._%')
);
CREATE TABLE dbo.EmployeeRoles (
    EmployeeID int NOT NULL,
    RoleID int NOT NULL,
    CONSTRAINT PK_EmployeeRoles PRIMARY KEY (EmployeeID, RoleID),
    CONSTRAINT FK_EmployeeRoles_Employee FOREIGN KEY (EmployeeID) REFERENCES dbo.Employee(ID),
    CONSTRAINT FK_EmployeeRoles_Role FOREIGN KEY (RoleID) REFERENCES dbo.[Role](ID)
);
CREATE TABLE dbo.Customer (
    ID int NOT NULL CONSTRAINT PK_Customer PRIMARY KEY,
    Name nvarchar(150) NOT NULL CONSTRAINT UQ_Customer_Name UNIQUE,
    LocalCustomerRepID int NULL,
    CONSTRAINT FK_Customer_Employee FOREIGN KEY (LocalCustomerRepID) REFERENCES dbo.Employee(ID)
);
CREATE TABLE dbo.Project (
    ID int NOT NULL CONSTRAINT PK_Project PRIMARY KEY,
    Name nvarchar(150) NOT NULL CONSTRAINT UQ_Project_Name UNIQUE,
    CustomerID int NOT NULL,
    StartDate date NOT NULL,
    EndDate date NULL,
    CONSTRAINT FK_Project_Customer FOREIGN KEY (CustomerID) REFERENCES dbo.Customer(ID),
    CONSTRAINT CK_Project_Dates CHECK (EndDate IS NULL OR EndDate >= StartDate)
);
CREATE TABLE dbo.TC_Task (
    ID int NOT NULL CONSTRAINT PK_TC_Task PRIMARY KEY,
    Name nvarchar(200) NOT NULL,
    ProjectID int NOT NULL,
    EmployeeID int NOT NULL,
    StartDate date NOT NULL,
    EndDate date NULL,
    CONSTRAINT FK_TC_Task_Project FOREIGN KEY (ProjectID) REFERENCES dbo.Project(ID),
    CONSTRAINT FK_TC_Task_Employee FOREIGN KEY (EmployeeID) REFERENCES dbo.Employee(ID),
    CONSTRAINT CK_TC_Task_Name CHECK (LEN(LTRIM(RTRIM(Name))) > 0),
    CONSTRAINT CK_TC_Task_Dates CHECK (EndDate IS NULL OR EndDate >= StartDate)
);
COMMIT;
GO
