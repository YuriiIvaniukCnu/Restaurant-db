USE RestaurantKursova
GO

ALTER TABLE Dish ADD
    ValidFrom DATETIME2 GENERATED ALWAYS AS ROW START HIDDEN NOT NULL
        CONSTRAINT DF_Dish_ValidFrom DEFAULT SYSUTCDATETIME(),
    ValidTo DATETIME2 GENERATED ALWAYS AS ROW END HIDDEN NOT NULL
        CONSTRAINT DF_Dish_ValidTo DEFAULT CONVERT(DATETIME2, '9999-12-31 23:59:59.9999999'),
    PERIOD FOR SYSTEM_TIME (ValidFrom, ValidTo)
GO

ALTER TABLE Dish SET (SYSTEM_VERSIONING = ON (HISTORY_TABLE = dbo.DishHistory))
GO

ALTER TABLE Client ADD
    ValidFrom DATETIME2 GENERATED ALWAYS AS ROW START HIDDEN NOT NULL
        CONSTRAINT DF_Client_ValidFrom DEFAULT SYSUTCDATETIME(),
    ValidTo DATETIME2 GENERATED ALWAYS AS ROW END HIDDEN NOT NULL
        CONSTRAINT DF_Client_ValidTo DEFAULT CONVERT(DATETIME2, '9999-12-31 23:59:59.9999999'),
    PERIOD FOR SYSTEM_TIME (ValidFrom, ValidTo)
GO

ALTER TABLE Client SET (SYSTEM_VERSIONING = ON (HISTORY_TABLE = dbo.ClientHistory))
GO

SELECT name, temporal_type_desc
FROM sys.tables
WHERE name IN (N'Dish', N'DishHistory', N'Client', N'ClientHistory')
ORDER BY name
GO

UPDATE Dish SET Price = 155.00 WHERE DishId = 1
GO
WAITFOR DELAY '00:00:01'
UPDATE Dish SET Price = 160.00 WHERE DishId = 1
GO

UPDATE Client SET DiscountPercent = 15, PhoneNumber = '+380679998877' WHERE ClientId = 1
GO

SELECT DishId, Name, Price, ValidFrom, ValidTo
FROM DishHistory
WHERE DishId = 1
ORDER BY ValidFrom
GO

SELECT DishId, Name, Price, ValidFrom, ValidTo
FROM Dish FOR SYSTEM_TIME ALL
WHERE DishId = 1
ORDER BY ValidFrom
GO

SELECT ClientId, FirstName, LastName, PhoneNumber, DiscountPercent, ValidFrom, ValidTo
FROM Client FOR SYSTEM_TIME ALL
WHERE ClientId = 1
ORDER BY ValidFrom
GO

DECLARE @Moment DATETIME2 = SYSUTCDATETIME()
WAITFOR DELAY '00:00:01'
UPDATE Dish SET Price = 100.00 WHERE DishId = 2

SELECT N'Меню на момент @Moment' AS Version, DishId, Name, Price
FROM Dish FOR SYSTEM_TIME AS OF @Moment
WHERE DishId IN (1, 2)

SELECT N'Меню зараз' AS Version, DishId, Name, Price
FROM Dish
WHERE DishId IN (1, 2)
GO

SELECT d.Name, d.Price AS CurrentPrice, COUNT(h.DishId) AS OldVersions
FROM Dish d
LEFT JOIN DishHistory h ON h.DishId = d.DishId
GROUP BY d.Name, d.Price
HAVING COUNT(h.DishId) > 0
ORDER BY d.Name
GO

SELECT od.OrderId, d.Name, od.UnitPrice AS PriceInOrder, d.Price AS PriceInMenuNow
FROM OrderDetails od
JOIN Dish d ON d.DishId = od.DishId
WHERE od.DishId = 1
GO

UPDATE DishHistory SET Price = 1 WHERE DishId = 1
GO
