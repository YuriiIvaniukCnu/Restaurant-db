USE RestaurantKursova
GO

EXEC sp_GetDish
GO

EXEC sp_GetDish @PageNumber = 2
GO

EXEC sp_GetDish @CategoryId = 2, @SortColumn = N'Price', @SortDirection = N'DESC'
GO

EXEC sp_GetDish @NamePart = N'сметан', @OnlyAvailable = 0
GO

EXEC sp_GetDish @SortColumn = N'Weight'
GO

DECLARE @Total INT
EXEC sp_GetOrders @DateFrom = '2026-11-20', @DateTo = '2026-11-21',
                  @Status = N'Закрите', @PageSize = 3, @TotalRows = @Total OUTPUT
SELECT @Total AS TotalRows, CEILING(@Total / 3.0) AS PagesCount
GO

EXEC sp_GetOrders @DateFrom = '2026-11-01', @DateTo = '2026-11-30', @ClientId = 3
GO

EXEC sp_GetOrders @DateFrom = '2026-11-30', @DateTo = '2026-11-01'
GO

BEGIN TRANSACTION
DECLARE @NewId INT
EXEC sp_SetDish @DishId = @NewId OUTPUT, @Name = N'Голубці', @CategoryId = 2,
                @Price = 175.00, @WeightGrams = 300
SELECT @NewId AS NewDishId
SELECT DishId, Name, CategoryId, Price FROM Dish WHERE DishId = @NewId
ROLLBACK TRANSACTION
GO

BEGIN TRANSACTION
DECLARE @Id INT = 3
EXEC sp_SetDish @DishId = @Id OUTPUT, @Name = N'Вареники з картоплею', @CategoryId = 2,
                @Price = 170.00, @WeightGrams = 350
SELECT DishId, Name, Price, ValidFrom, ValidTo
FROM Dish FOR SYSTEM_TIME ALL
WHERE DishId = 3
ROLLBACK TRANSACTION
GO

DECLARE @NewId INT
EXEC sp_SetDish @DishId = @NewId OUTPUT, @Name = N'Узвар', @CategoryId = 5, @Price = 40
GO

DECLARE @NewId INT
EXEC sp_SetDish @DishId = @NewId OUTPUT, @Name = N'Тестова страва', @CategoryId = 1, @Price = -5
GO

BEGIN TRANSACTION
SELECT IngredientId, Name, StockQuantity AS StockBefore FROM Ingredient WHERE IngredientId IN (2, 3, 9)

DECLARE @DetailId INT
EXEC sp_SetOrderDetails @OrderId = 7, @DishId = 1, @Quantity = 2, @OrderDetailId = @DetailId OUTPUT
SELECT @DetailId AS NewOrderDetailId

SELECT OrderDetailId, OrderId, DishId, Quantity, UnitPrice, State FROM OrderDetails WHERE OrderDetailId = @DetailId
SELECT IngredientId, Name, StockQuantity AS StockAfter FROM Ingredient WHERE IngredientId IN (2, 3, 9)
ROLLBACK TRANSACTION
GO

EXEC sp_SetOrderDetails @OrderId = 1, @DishId = 1
GO

EXEC sp_SetOrderDetails @OrderId = 7, @DishId = 8
GO

EXEC sp_SetOrderDetails @OrderId = 7, @DishId = 4, @Quantity = 100
GO

SELECT COUNT(*) AS DetailsInOrder7 FROM OrderDetails WHERE OrderId = 7
SELECT Name, StockQuantity FROM Ingredient WHERE IngredientId = 1
GO
