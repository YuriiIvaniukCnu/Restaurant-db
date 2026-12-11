USE RestaurantKursova
GO

SET NOCOUNT ON

DECLARE @RowsToAdd INT = 10000
DECLARE @i INT = 1
DECLARE @OrderDate DATETIME2(0)
DECLARE @OrderType NVARCHAR(20)
DECLARE @TableId INT

BEGIN TRANSACTION

WHILE @i <= @RowsToAdd
BEGIN
    SET @OrderDate = DATEADD(MINUTE, ABS(CHECKSUM(NEWID())) % (1096 * 24 * 60), '2023-01-01')

    IF @i % 3 = 0
    BEGIN
        SET @OrderType = N'З собою'
        SET @TableId = NULL
    END
    ELSE
    BEGIN
        SET @OrderType = N'У залі'
        SET @TableId = ABS(CHECKSUM(NEWID())) % 6 + 1
    END

    INSERT INTO Orders (OrderDate, OrderType, TableId, ClientId, EmployeeId, GuestsNumber, DiscountPercent, Status, ClosedAt)
    VALUES (
        @OrderDate,
        @OrderType,
        @TableId,
        ABS(CHECKSUM(NEWID())) % 6 + 1,
        ABS(CHECKSUM(NEWID())) % 2 + 1,
        CASE WHEN @TableId IS NULL THEN NULL ELSE 2 END,
        0,
        N'Закрите',
        DATEADD(MINUTE, 60, @OrderDate)
    )

    SET @i = @i + 1
END

COMMIT TRANSACTION
SET NOCOUNT OFF
GO

SELECT COUNT(*) AS OrdersCount FROM Orders
GO

DROP INDEX IF EXISTS IX_Orders_OrderDate ON Orders
GO

SET STATISTICS IO ON
SET STATISTICS TIME ON
GO

SELECT OrderId, OrderDate, OrderType, ClientId
FROM Orders
WHERE OrderDate >= '2025-06-15' AND OrderDate < '2025-06-16'
GO

SET STATISTICS IO OFF
SET STATISTICS TIME OFF
GO

CREATE NONCLUSTERED INDEX IX_Orders_OrderDate ON Orders (OrderDate)
GO

SET STATISTICS IO ON
SET STATISTICS TIME ON
GO

SELECT OrderId, OrderDate, OrderType, ClientId
FROM Orders
WHERE OrderDate >= '2025-06-15' AND OrderDate < '2025-06-16'
GO

SET STATISTICS IO OFF
SET STATISTICS TIME OFF
GO
