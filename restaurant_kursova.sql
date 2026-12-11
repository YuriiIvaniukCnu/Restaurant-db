CREATE DATABASE RestaurantKursova
GO

USE RestaurantKursova
GO

CREATE TABLE DishCategory (
    CategoryId INT IDENTITY(1, 1) CONSTRAINT PK_DishCategory PRIMARY KEY,
    Name NVARCHAR(50) NOT NULL CONSTRAINT UQ_DishCategory_Name UNIQUE
)
GO

CREATE TABLE Position (
    PositionId INT IDENTITY(1, 1) CONSTRAINT PK_Position PRIMARY KEY,
    Name NVARCHAR(50) NOT NULL CONSTRAINT UQ_Position_Name UNIQUE
)
GO

CREATE TABLE Dish (
    DishId INT IDENTITY(1, 1) CONSTRAINT PK_Dish PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL CONSTRAINT UQ_Dish_Name UNIQUE,
    CategoryId INT NOT NULL,
    Price DECIMAL(10, 2) NOT NULL,
    WeightGrams INT NULL,
    IsAvailable BIT NOT NULL CONSTRAINT DF_Dish_IsAvailable DEFAULT 1,
    CONSTRAINT FK_Dish_Category FOREIGN KEY (CategoryId) REFERENCES DishCategory (CategoryId),
    CONSTRAINT CK_Dish_Price CHECK (Price > 0),
    CONSTRAINT CK_Dish_WeightGrams CHECK (WeightGrams IS NULL OR WeightGrams > 0)
)
GO

CREATE TABLE Recipe (
    RecipeId INT IDENTITY(1, 1) CONSTRAINT PK_Recipe PRIMARY KEY,
    DishId INT NOT NULL CONSTRAINT UQ_Recipe_DishId UNIQUE,
    CookingProcess NVARCHAR(2000) NULL,
    CookingTimeMinutes INT NULL,
    Department NVARCHAR(20) NOT NULL,
    CreatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_Recipe_CreatedAt DEFAULT SYSDATETIME(),
    CONSTRAINT FK_Recipe_Dish FOREIGN KEY (DishId) REFERENCES Dish (DishId),
    CONSTRAINT CK_Recipe_CookingTimeMinutes CHECK (CookingTimeMinutes IS NULL OR CookingTimeMinutes > 0),
    CONSTRAINT CK_Recipe_Department CHECK (Department IN (N'Кухня', N'Бар'))
)
GO

CREATE TABLE Ingredient (
    IngredientId INT IDENTITY(1, 1) CONSTRAINT PK_Ingredient PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL CONSTRAINT UQ_Ingredient_Name UNIQUE,
    MeasurementUnit NVARCHAR(5) NOT NULL,
    PricePerUnit DECIMAL(10, 2) NOT NULL,
    StockQuantity DECIMAL(10, 3) NOT NULL CONSTRAINT DF_Ingredient_StockQuantity DEFAULT 0,
    CONSTRAINT CK_Ingredient_MeasurementUnit CHECK (MeasurementUnit IN (N'кг', N'л', N'шт')),
    CONSTRAINT CK_Ingredient_PricePerUnit CHECK (PricePerUnit > 0),
    CONSTRAINT CK_Ingredient_StockQuantity CHECK (StockQuantity >= 0)
)
GO

CREATE TABLE RecipeContents (
    RecipeId INT NOT NULL,
    IngredientId INT NOT NULL,
    Quantity DECIMAL(10, 3) NOT NULL,
    CONSTRAINT PK_RecipeContents PRIMARY KEY (RecipeId, IngredientId),
    CONSTRAINT FK_RecipeContents_Recipe FOREIGN KEY (RecipeId) REFERENCES Recipe (RecipeId),
    CONSTRAINT FK_RecipeContents_Ingredient FOREIGN KEY (IngredientId) REFERENCES Ingredient (IngredientId),
    CONSTRAINT CK_RecipeContents_Quantity CHECK (Quantity > 0)
)
GO

CREATE TABLE Client (
    ClientId INT IDENTITY(1, 1) CONSTRAINT PK_Client PRIMARY KEY,
    FirstName NVARCHAR(50) NOT NULL,
    LastName NVARCHAR(50) NOT NULL,
    PhoneNumber VARCHAR(13) NOT NULL CONSTRAINT UQ_Client_PhoneNumber UNIQUE,
    DiscountPercent DECIMAL(5, 2) NOT NULL CONSTRAINT DF_Client_DiscountPercent DEFAULT 0,
    BirthDate DATE NULL,
    CreatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_Client_CreatedAt DEFAULT SYSDATETIME(),
    CONSTRAINT CK_Client_FirstName CHECK (LEN(FirstName) >= 2 AND FirstName NOT LIKE N'%[0-9]%'),
    CONSTRAINT CK_Client_LastName CHECK (LEN(LastName) >= 2 AND LastName NOT LIKE N'%[0-9]%'),
    CONSTRAINT CK_Client_PhoneNumber CHECK (PhoneNumber LIKE '+380[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
    CONSTRAINT CK_Client_DiscountPercent CHECK (DiscountPercent BETWEEN 0 AND 100),
    CONSTRAINT CK_Client_BirthDate CHECK (BirthDate IS NULL OR (BirthDate > '1920-01-01' AND BirthDate < GETDATE()))
)
GO

CREATE TABLE Employee (
    EmployeeId INT IDENTITY(1, 1) CONSTRAINT PK_Employee PRIMARY KEY,
    FirstName NVARCHAR(50) NOT NULL,
    LastName NVARCHAR(50) NOT NULL,
    MiddleName NVARCHAR(50) NULL,
    PositionId INT NOT NULL,
    PhoneNumber VARCHAR(13) NOT NULL CONSTRAINT UQ_Employee_PhoneNumber UNIQUE,
    HireDate DATE NOT NULL CONSTRAINT DF_Employee_HireDate DEFAULT CAST(GETDATE() AS DATE),
    FireDate DATE NULL,
    CONSTRAINT FK_Employee_Position FOREIGN KEY (PositionId) REFERENCES Position (PositionId),
    CONSTRAINT CK_Employee_FirstName CHECK (LEN(FirstName) >= 2 AND FirstName NOT LIKE N'%[0-9]%'),
    CONSTRAINT CK_Employee_LastName CHECK (LEN(LastName) >= 2 AND LastName NOT LIKE N'%[0-9]%'),
    CONSTRAINT CK_Employee_PhoneNumber CHECK (PhoneNumber LIKE '+380[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
    CONSTRAINT CK_Employee_FireDate CHECK (FireDate IS NULL OR FireDate >= HireDate)
)
GO

CREATE TABLE Schedule (
    ScheduleId INT IDENTITY(1, 1) CONSTRAINT PK_Schedule PRIMARY KEY,
    EmployeeId INT NOT NULL,
    ShiftDate DATE NOT NULL,
    PlannedStart TIME(0) NOT NULL,
    PlannedEnd TIME(0) NOT NULL,
    ActualStart TIME(0) NULL,
    ActualEnd TIME(0) NULL,
    CONSTRAINT FK_Schedule_Employee FOREIGN KEY (EmployeeId) REFERENCES Employee (EmployeeId),
    CONSTRAINT UQ_Schedule_Employee_ShiftDate UNIQUE (EmployeeId, ShiftDate),
    CONSTRAINT CK_Schedule_PlannedEnd CHECK (PlannedEnd > PlannedStart),
    CONSTRAINT CK_Schedule_ActualEnd CHECK (ActualEnd IS NULL OR (ActualStart IS NOT NULL AND ActualEnd > ActualStart))
)
GO

CREATE TABLE RestaurantTable (
    TableId INT IDENTITY(1, 1) CONSTRAINT PK_RestaurantTable PRIMARY KEY,
    TableNumber INT NOT NULL CONSTRAINT UQ_RestaurantTable_TableNumber UNIQUE,
    Capacity INT NOT NULL,
    CONSTRAINT CK_RestaurantTable_TableNumber CHECK (TableNumber > 0),
    CONSTRAINT CK_RestaurantTable_Capacity CHECK (Capacity BETWEEN 1 AND 20)
)
GO

CREATE TABLE Booking (
    BookingId INT IDENTITY(1, 1) CONSTRAINT PK_Booking PRIMARY KEY,
    ClientId INT NOT NULL,
    TableId INT NOT NULL,
    EmployeeId INT NOT NULL,
    StartTime DATETIME2(0) NOT NULL,
    EndTime DATETIME2(0) NOT NULL,
    GuestsNumber INT NOT NULL,
    Status NVARCHAR(20) NOT NULL CONSTRAINT DF_Booking_Status DEFAULT N'Очікує',
    Comment NVARCHAR(500) NULL,
    CreatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_Booking_CreatedAt DEFAULT SYSDATETIME(),
    CONSTRAINT FK_Booking_Client FOREIGN KEY (ClientId) REFERENCES Client (ClientId),
    CONSTRAINT FK_Booking_Table FOREIGN KEY (TableId) REFERENCES RestaurantTable (TableId),
    CONSTRAINT FK_Booking_Employee FOREIGN KEY (EmployeeId) REFERENCES Employee (EmployeeId),
    CONSTRAINT CK_Booking_EndTime CHECK (EndTime > StartTime),
    CONSTRAINT CK_Booking_GuestsNumber CHECK (GuestsNumber > 0),
    CONSTRAINT CK_Booking_Status CHECK (Status IN (N'Очікує', N'Підтверджено', N'Скасовано', N'Завершено'))
)
GO

CREATE TABLE Orders (
    OrderId INT IDENTITY(1, 1) CONSTRAINT PK_Orders PRIMARY KEY,
    OrderDate DATETIME2(0) NOT NULL CONSTRAINT DF_Orders_OrderDate DEFAULT SYSDATETIME(),
    OrderType NVARCHAR(20) NOT NULL,
    TableId INT NULL,
    ClientId INT NULL,
    EmployeeId INT NOT NULL,
    GuestsNumber INT NULL,
    DiscountPercent DECIMAL(5, 2) NOT NULL CONSTRAINT DF_Orders_DiscountPercent DEFAULT 0,
    Status NVARCHAR(20) NOT NULL CONSTRAINT DF_Orders_Status DEFAULT N'Відкрите',
    ClosedAt DATETIME2(0) NULL,
    CONSTRAINT FK_Orders_Table FOREIGN KEY (TableId) REFERENCES RestaurantTable (TableId),
    CONSTRAINT FK_Orders_Client FOREIGN KEY (ClientId) REFERENCES Client (ClientId),
    CONSTRAINT FK_Orders_Employee FOREIGN KEY (EmployeeId) REFERENCES Employee (EmployeeId),
    CONSTRAINT CK_Orders_OrderType CHECK (OrderType IN (N'У залі', N'З собою', N'Доставка')),
    CONSTRAINT CK_Orders_TableId CHECK (
        (OrderType = N'У залі' AND TableId IS NOT NULL)
        OR (OrderType <> N'У залі' AND TableId IS NULL)
    ),
    CONSTRAINT CK_Orders_GuestsNumber CHECK (GuestsNumber IS NULL OR GuestsNumber > 0),
    CONSTRAINT CK_Orders_DiscountPercent CHECK (DiscountPercent BETWEEN 0 AND 100),
    CONSTRAINT CK_Orders_Status CHECK (Status IN (N'Відкрите', N'Закрите', N'Скасоване')),
    CONSTRAINT CK_Orders_ClosedAt CHECK (ClosedAt IS NULL OR ClosedAt >= OrderDate),
    CONSTRAINT CK_Orders_StatusClosedAt CHECK (
        (Status = N'Закрите' AND ClosedAt IS NOT NULL)
        OR (Status = N'Відкрите' AND ClosedAt IS NULL)
        OR Status = N'Скасоване'
    )
)
GO

CREATE TABLE OrderDetails (
    OrderDetailId INT IDENTITY(1, 1) CONSTRAINT PK_OrderDetails PRIMARY KEY,
    OrderId INT NOT NULL,
    DishId INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(10, 2) NOT NULL,
    State NVARCHAR(20) NOT NULL CONSTRAINT DF_OrderDetails_State DEFAULT N'Замовлено',
    Comment NVARCHAR(200) NULL,
    CreatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_OrderDetails_CreatedAt DEFAULT SYSDATETIME(),
    CONSTRAINT FK_OrderDetails_Order FOREIGN KEY (OrderId) REFERENCES Orders (OrderId),
    CONSTRAINT FK_OrderDetails_Dish FOREIGN KEY (DishId) REFERENCES Dish (DishId),
    CONSTRAINT CK_OrderDetails_Quantity CHECK (Quantity > 0),
    CONSTRAINT CK_OrderDetails_UnitPrice CHECK (UnitPrice > 0),
    CONSTRAINT CK_OrderDetails_State CHECK (State IN (N'Замовлено', N'Готується', N'Подано', N'Скасовано'))
)
GO

CREATE TABLE Payment (
    PaymentId INT IDENTITY(1, 1) CONSTRAINT PK_Payment PRIMARY KEY,
    OrderId INT NOT NULL,
    EmployeeId INT NOT NULL,
    Amount DECIMAL(10, 2) NOT NULL,
    PaymentType NVARCHAR(20) NOT NULL,
    PaidAt DATETIME2(0) NOT NULL CONSTRAINT DF_Payment_PaidAt DEFAULT SYSDATETIME(),
    CONSTRAINT FK_Payment_Order FOREIGN KEY (OrderId) REFERENCES Orders (OrderId),
    CONSTRAINT FK_Payment_Employee FOREIGN KEY (EmployeeId) REFERENCES Employee (EmployeeId),
    CONSTRAINT CK_Payment_Amount CHECK (Amount > 0),
    CONSTRAINT CK_Payment_PaymentType CHECK (PaymentType IN (N'Готівка', N'Картка'))
)
GO

CREATE INDEX IX_Dish_CategoryId ON Dish (CategoryId)
CREATE INDEX IX_RecipeContents_IngredientId ON RecipeContents (IngredientId)
CREATE INDEX IX_Booking_TableId ON Booking (TableId)
CREATE INDEX IX_Booking_ClientId ON Booking (ClientId)
CREATE INDEX IX_Orders_ClientId ON Orders (ClientId)
CREATE INDEX IX_OrderDetails_OrderId ON OrderDetails (OrderId)
CREATE INDEX IX_OrderDetails_DishId ON OrderDetails (DishId)
CREATE INDEX IX_Payment_OrderId ON Payment (OrderId)
GO

CREATE VIEW vOrderTotal AS
SELECT
    o.OrderId,
    o.OrderDate,
    o.Status,
    SUM(od.Quantity * od.UnitPrice) AS TotalBeforeDiscount,
    CAST(SUM(od.Quantity * od.UnitPrice) * (100 - o.DiscountPercent) / 100 AS DECIMAL(10, 2)) AS TotalToPay
FROM Orders o
JOIN OrderDetails od ON od.OrderId = o.OrderId
WHERE od.State <> N'Скасовано'
GROUP BY o.OrderId, o.OrderDate, o.Status, o.DiscountPercent
GO
