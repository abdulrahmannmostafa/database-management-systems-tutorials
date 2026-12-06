/* 
   STEP 1 — Create a fresh demo database
*/
USE master;
GO
IF DB_ID(N'ShopDemo') IS NOT NULL
BEGIN
    ALTER DATABASE ShopDemo SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE ShopDemo;
END;
GO
CREATE DATABASE ShopDemo;
GO
USE ShopDemo;
GO


/* 
   STEP 1 — Tables and sample data (a small online shop)
*/
CREATE TABLE dbo.Customers (
    CustomerId  INT IDENTITY(1,1) PRIMARY KEY,
    FullName    NVARCHAR(100) NOT NULL,
    Email       NVARCHAR(150) NOT NULL UNIQUE,
    City        NVARCHAR(50)  NOT NULL
);

CREATE TABLE dbo.Products (
    ProductId   INT IDENTITY(1,1) PRIMARY KEY,
    Name        NVARCHAR(100) NOT NULL,
    Category    NVARCHAR(50)  NOT NULL,
    Price       DECIMAL(10,2) NOT NULL CHECK (Price > 0),
    Stock       INT           NOT NULL,
    CONSTRAINT CK_Products_Stock CHECK (Stock >= 0)
);

CREATE TABLE dbo.Orders (
    OrderId     INT IDENTITY(1,1) PRIMARY KEY,
    CustomerId  INT  NOT NULL REFERENCES dbo.Customers(CustomerId),
    OrderDate   DATE NOT NULL DEFAULT (CAST(GETDATE() AS DATE)),
    Status      NVARCHAR(20) NOT NULL DEFAULT (N'Placed')
);

CREATE TABLE dbo.OrderItems (
    OrderItemId INT IDENTITY(1,1) PRIMARY KEY,
    OrderId     INT NOT NULL REFERENCES dbo.Orders(OrderId),
    ProductId   INT NOT NULL REFERENCES dbo.Products(ProductId),
    Quantity    INT NOT NULL CHECK (Quantity > 0),
    UnitPrice   DECIMAL(10,2) NOT NULL
);
GO

INSERT INTO dbo.Customers (FullName, Email, City) VALUES
 (N'Ahmed Hassan',   N'ahmed.hassan@example.com',   N'Cairo'),
 (N'Mona Adel',      N'mona.adel@example.com',      N'Giza'),
 (N'Omar Khaled',    N'omar.khaled@example.com',    N'Alexandria'),
 (N'Salma Youssef',  N'salma.youssef@example.com',  N'Cairo'),
 (N'Karim Mostafa',  N'karim.mostafa@example.com',  N'Mansoura'),
 (N'Nour El-Din',    N'nour.eldin@example.com',     N'Tanta');

INSERT INTO dbo.Products (Name, Category, Price, Stock) VALUES
 (N'Laptop 14"',          N'Electronics', 28000.00, 10),
 (N'Wireless Mouse',      N'Electronics',   450.00, 60),
 (N'USB-C Charger',       N'Electronics',   900.00, 35),
 (N'Office Chair',        N'Furniture',    5200.00,  8),
 (N'Standing Desk',       N'Furniture',   12500.00,  3),
 (N'Notebook (pack of 5)',N'Stationery',    150.00, 200),
 (N'Gel Pens (pack of 10)',N'Stationery',    120.00, 150),
 (N'Desk Lamp',           N'Furniture',     750.00, 25);

INSERT INTO dbo.Orders (CustomerId, OrderDate, Status) VALUES
 (1, '2026-09-03', N'Delivered'),
 (2, '2026-09-10', N'Delivered'),
 (3, '2026-09-18', N'Delivered'),
 (1, '2026-10-02', N'Delivered'),
 (4, '2026-10-09', N'Delivered'),
 (5, '2026-10-21', N'Shipped'),
 (2, '2026-11-01', N'Shipped'),
 (6, '2026-11-07', N'Placed'),
 (3, '2026-11-15', N'Placed'),
 (4, '2026-11-20', N'Placed');

INSERT INTO dbo.OrderItems (OrderId, ProductId, Quantity, UnitPrice) VALUES
 (1, 1, 1, 28000.00), (1, 2, 1,   450.00),
 (2, 6, 4,   150.00), (2, 7, 2,   120.00),
 (3, 4, 1,  5200.00), (3, 8, 1,   750.00),
 (4, 3, 2,   900.00),
 (5, 5, 1, 12500.00),
 (6, 1, 1, 28000.00), (6, 3, 1,   900.00),
 (7, 6, 10,  150.00),
 (8, 2, 3,   450.00), (8, 8, 2,   750.00),
 (9, 4, 2,  5200.00),
 (10, 7, 5,  120.00), (10, 6, 3,  150.00);
GO

-- Quick look at the data
SELECT * FROM dbo.Customers;
SELECT * FROM dbo.Products;
SELECT * FROM dbo.Orders;
SELECT * FROM dbo.OrderItems;
GO


/* 
   STEP 2 — Your first stored procedure: input parameter + return code
*/
CREATE OR ALTER PROCEDURE dbo.usp_GetCustomerOrders
    @CustomerId INT
AS
BEGIN
    -- Suppresses unnecessary row-count messages
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Customers WHERE CustomerId = @CustomerId)
        RETURN 1;   -- 1 = customer not found (our own convention)

    SELECT  o.OrderId,
            o.OrderDate,
            o.Status,
            COUNT(oi.OrderItemId)              AS Items,
            SUM(oi.Quantity * oi.UnitPrice)    AS OrderTotal
    FROM    dbo.Orders o
    JOIN    dbo.OrderItems oi ON oi.OrderId = o.OrderId
    WHERE   o.CustomerId = @CustomerId
    GROUP BY o.OrderId, o.OrderDate, o.Status
    ORDER BY o.OrderDate DESC;

    RETURN 0;       -- 0 = success
END;
GO

-- Call it (also try: right-click the procedure in Object Explorer -> Execute Stored Procedure ...)
EXEC dbo.usp_GetCustomerOrders @CustomerId = 1;

-- Reading the return code
DECLARE @rc INT;

EXEC @rc = dbo.usp_GetCustomerOrders @CustomerId = 999;

SELECT @rc AS ReturnCode;   -- 1 = not found

GO


/* 
   STEP 3 — OUTPUT parameters
   Our app asks "how much has this customer spent?" and
   wants a single value back, not a whole table
 */
CREATE OR ALTER PROCEDURE dbo.usp_GetCustomerStats
    @CustomerId   INT,
    @OrderCount   INT           OUTPUT,
    @TotalSpent   DECIMAL(12,2) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT  @OrderCount = COUNT(DISTINCT o.OrderId),
            @TotalSpent = ISNULL(SUM(oi.Quantity * oi.UnitPrice), 0)
    FROM    dbo.Orders o
    JOIN    dbo.OrderItems oi ON oi.OrderId = o.OrderId
    WHERE   o.CustomerId = @CustomerId;
END;

GO

DECLARE @cnt INT, @total DECIMAL(12,2);

EXEC dbo.usp_GetCustomerStats
     @CustomerId = 1,
     @OrderCount = @cnt   OUTPUT,
     @TotalSpent = @total OUTPUT;

SELECT @cnt AS OrderCount, @total AS TotalSpent;

GO


/* 
   CLEANUP (run only when you are done with the lesson)
 */
 --USE master;
 --ALTER DATABASE ShopDemo SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
 --DROP DATABASE ShopDemo;