USE RestaurantKursova
GO

INSERT INTO Dish (Name, CategoryId, Price) VALUES (N'Тестова страва', 1, -10)
GO

INSERT INTO Orders (OrderType, TableId, EmployeeId) VALUES (N'У залі', NULL, 1)
GO

INSERT INTO Booking (ClientId, TableId, EmployeeId, StartTime, EndTime, GuestsNumber)
VALUES (1, 1, 4, '2026-12-20 20:00', '2026-12-20 18:00', 2)
GO

INSERT INTO Client (FirstName, LastName, PhoneNumber) VALUES (N'Іван', N'Петренко', '0671234567')
GO

INSERT INTO Client (FirstName, LastName, PhoneNumber) VALUES (N'Іван', N'Петренко', '+380501234567')
GO

INSERT INTO OrderDetails (OrderId, DishId, Quantity, UnitPrice) VALUES (1, 999, 1, 100)
GO

BEGIN TRANSACTION
INSERT INTO Client (FirstName, LastName, PhoneNumber) VALUES (N'Іван', N'Петренко', '+380671234500')
SELECT ClientId, FirstName, LastName, DiscountPercent, CreatedAt
FROM Client
WHERE PhoneNumber = '+380671234500'
ROLLBACK TRANSACTION
GO
