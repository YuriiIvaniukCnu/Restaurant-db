USE RestaurantKursova
GO

SELECT o.OrderId, o.OrderDate, d.Name AS DishName,
       od.Quantity, od.UnitPrice,
       od.Quantity * od.UnitPrice AS LineTotal
FROM Orders o
JOIN OrderDetails od ON od.OrderId = o.OrderId
JOIN Dish d ON d.DishId = od.DishId
WHERE o.OrderId = 2
ORDER BY od.OrderDetailId
GO

SELECT c.Name AS Category, d.Name AS Dish, d.Price, d.WeightGrams
FROM Dish d
JOIN DishCategory c ON c.CategoryId = d.CategoryId
WHERE d.IsAvailable = 1
ORDER BY c.Name, d.Price DESC
GO

SELECT d.Name AS Dish, d.Price,
       CAST(SUM(rc.Quantity * i.PricePerUnit) AS DECIMAL(10, 2)) AS CostPrice
FROM Dish d
JOIN Recipe r ON r.DishId = d.DishId
JOIN RecipeContents rc ON rc.RecipeId = r.RecipeId
JOIN Ingredient i ON i.IngredientId = rc.IngredientId
GROUP BY d.Name, d.Price
ORDER BY CostPrice DESC
GO

SELECT CAST(OrderDate AS DATE) AS OrderDay,
       COUNT(*) AS OrdersCount,
       SUM(TotalToPay) AS Revenue
FROM vOrderTotal
WHERE Status = N'Закрите'
GROUP BY CAST(OrderDate AS DATE)
ORDER BY OrderDay
GO

SELECT TOP 5 d.Name AS Dish,
       SUM(od.Quantity) AS TotalQuantity,
       SUM(od.Quantity * od.UnitPrice) AS Revenue
FROM OrderDetails od
JOIN Dish d ON d.DishId = od.DishId
WHERE od.State <> N'Скасовано'
GROUP BY d.Name
ORDER BY TotalQuantity DESC, d.Name
GO

SELECT c.Name AS Category,
       COUNT(*) AS DishesCount,
       CAST(AVG(d.Price) AS DECIMAL(10, 2)) AS AvgPrice
FROM Dish d
JOIN DishCategory c ON c.CategoryId = d.CategoryId
GROUP BY c.Name
HAVING COUNT(*) >= 2
ORDER BY AvgPrice DESC
GO

SELECT e.LastName, e.FirstName, p.Name AS Position,
       s.ShiftDate, s.PlannedStart, s.ActualStart,
       DATEDIFF(MINUTE, s.PlannedStart, s.ActualStart) AS LateMinutes
FROM Schedule s
JOIN Employee e ON e.EmployeeId = s.EmployeeId
JOIN Position p ON p.PositionId = e.PositionId
WHERE s.ActualStart > s.PlannedStart
ORDER BY LateMinutes DESC
GO

DECLARE @From DATETIME2(0) = '2026-12-12 19:30'
DECLARE @To DATETIME2(0) = '2026-12-12 21:00'
DECLARE @Guests INT = 3

SELECT t.TableNumber, t.Capacity
FROM RestaurantTable t
WHERE t.Capacity >= @Guests
  AND NOT EXISTS (
        SELECT 1
        FROM Booking b
        WHERE b.TableId = t.TableId
          AND b.Status IN (N'Очікує', N'Підтверджено')
          AND b.StartTime < @To
          AND b.EndTime > @From
      )
ORDER BY t.Capacity, t.TableNumber
GO
