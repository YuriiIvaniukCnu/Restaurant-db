USE RestaurantKursova
GO

CREATE OR ALTER PROCEDURE sp_GetDish
    @CategoryId INT = NULL,
    @NamePart NVARCHAR(50) = NULL,
    @MaxPrice DECIMAL(10, 2) = NULL,
    @OnlyAvailable BIT = 1,
    @SortColumn NVARCHAR(10) = N'Name',
    @SortDirection NVARCHAR(4) = N'ASC',
    @PageNumber INT = 1,
    @PageSize INT = 5
AS
BEGIN
    SET NOCOUNT ON

    IF @PageNumber < 1 OR @PageSize < 1
    BEGIN
        THROW 50001, N'Номер сторінки і розмір сторінки мають бути більші за 0', 1
    END
    IF @SortColumn NOT IN (N'Name', N'Price')
    BEGIN
        THROW 50002, N'Сортувати можна тільки за Name або Price', 1
    END
    IF @SortDirection NOT IN (N'ASC', N'DESC')
    BEGIN
        THROW 50003, N'Напрям сортування має бути ASC або DESC', 1
    END
    IF @MaxPrice IS NOT NULL AND @MaxPrice <= 0
    BEGIN
        THROW 50004, N'Максимальна ціна має бути більша за 0', 1
    END

    SELECT d.DishId, d.Name, c.Name AS Category, d.Price, d.WeightGrams, d.IsAvailable
    FROM Dish d
    JOIN DishCategory c ON c.CategoryId = d.CategoryId
    WHERE (@CategoryId IS NULL OR d.CategoryId = @CategoryId)
      AND (@NamePart IS NULL OR d.Name LIKE N'%' + @NamePart + N'%')
      AND (@MaxPrice IS NULL OR d.Price <= @MaxPrice)
      AND (@OnlyAvailable = 0 OR d.IsAvailable = 1)
    ORDER BY
        CASE WHEN @SortColumn = N'Name' AND @SortDirection = N'ASC' THEN d.Name END ASC,
        CASE WHEN @SortColumn = N'Name' AND @SortDirection = N'DESC' THEN d.Name END DESC,
        CASE WHEN @SortColumn = N'Price' AND @SortDirection = N'ASC' THEN d.Price END ASC,
        CASE WHEN @SortColumn = N'Price' AND @SortDirection = N'DESC' THEN d.Price END DESC,
        d.DishId
    OFFSET (@PageNumber - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY
END
GO

CREATE OR ALTER PROCEDURE sp_GetOrders
    @DateFrom DATE,
    @DateTo DATE,
    @Status NVARCHAR(20) = NULL,
    @ClientId INT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 10,
    @TotalRows INT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON

    IF @DateFrom IS NULL OR @DateTo IS NULL
    BEGIN
        THROW 50011, N'Треба вказати обидві дати періоду', 1
    END
    IF @DateFrom > @DateTo
    BEGIN
        THROW 50012, N'Дата початку не може бути пізніше за дату кінця', 1
    END
    IF @Status IS NOT NULL AND @Status NOT IN (N'Відкрите', N'Закрите', N'Скасоване')
    BEGIN
        THROW 50013, N'Статус має бути Відкрите, Закрите або Скасоване', 1
    END
    IF @PageNumber < 1 OR @PageSize < 1
    BEGIN
        THROW 50014, N'Номер сторінки і розмір сторінки мають бути більші за 0', 1
    END

    SELECT @TotalRows = COUNT(*)
    FROM Orders o
    WHERE o.OrderDate >= @DateFrom AND o.OrderDate < DATEADD(DAY, 1, @DateTo)
      AND (@Status IS NULL OR o.Status = @Status)
      AND (@ClientId IS NULL OR o.ClientId = @ClientId)

    SELECT o.OrderId, o.OrderDate, o.OrderType, o.Status,
           c.LastName + N' ' + c.FirstName AS Client,
           e.LastName AS Waiter,
           t.TotalToPay
    FROM Orders o
    JOIN Employee e ON e.EmployeeId = o.EmployeeId
    LEFT JOIN Client c ON c.ClientId = o.ClientId
    LEFT JOIN vOrderTotal t ON t.OrderId = o.OrderId
    WHERE o.OrderDate >= @DateFrom AND o.OrderDate < DATEADD(DAY, 1, @DateTo)
      AND (@Status IS NULL OR o.Status = @Status)
      AND (@ClientId IS NULL OR o.ClientId = @ClientId)
    ORDER BY o.OrderDate DESC
    OFFSET (@PageNumber - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY
END
GO

CREATE OR ALTER PROCEDURE sp_SetDish
    @DishId INT = NULL OUTPUT,
    @Name NVARCHAR(100),
    @CategoryId INT,
    @Price DECIMAL(10, 2),
    @WeightGrams INT = NULL,
    @IsAvailable BIT = 1
AS
BEGIN
    SET NOCOUNT ON

    IF @Name IS NULL OR LEN(LTRIM(RTRIM(@Name))) < 2
    BEGIN
        THROW 50021, N'Назва страви має містити хоча б 2 символи', 1
    END
    IF @Price IS NULL OR @Price <= 0
    BEGIN
        THROW 50022, N'Ціна має бути більша за 0', 1
    END
    IF NOT EXISTS (SELECT 1 FROM DishCategory WHERE CategoryId = @CategoryId)
    BEGIN
        THROW 50023, N'Такої категорії немає', 1
    END
    IF @DishId IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Dish WHERE DishId = @DishId)
    BEGIN
        THROW 50024, N'Страви з таким номером немає', 1
    END
    IF EXISTS (SELECT 1 FROM Dish WHERE Name = @Name AND (@DishId IS NULL OR DishId <> @DishId))
    BEGIN
        THROW 50025, N'Страва з такою назвою вже є в меню', 1
    END

    BEGIN TRY
        IF @DishId IS NULL
        BEGIN
            INSERT INTO Dish (Name, CategoryId, Price, WeightGrams, IsAvailable)
            VALUES (@Name, @CategoryId, @Price, @WeightGrams, @IsAvailable)

            SET @DishId = SCOPE_IDENTITY()
        END
        ELSE
        BEGIN
            UPDATE Dish
            SET Name = @Name,
                CategoryId = @CategoryId,
                Price = @Price,
                WeightGrams = @WeightGrams,
                IsAvailable = @IsAvailable
            WHERE DishId = @DishId
        END
    END TRY
    BEGIN CATCH
        THROW
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE sp_SetOrderDetails
    @OrderId INT,
    @DishId INT,
    @Quantity INT = 1,
    @Comment NVARCHAR(200) = NULL,
    @OrderDetailId INT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON

    IF @Quantity IS NULL OR @Quantity < 1
    BEGIN
        THROW 50031, N'Кількість має бути не менше 1', 1
    END
    IF NOT EXISTS (SELECT 1 FROM Orders WHERE OrderId = @OrderId)
    BEGIN
        THROW 50032, N'Замовлення з таким номером немає', 1
    END
    IF NOT EXISTS (SELECT 1 FROM Orders WHERE OrderId = @OrderId AND Status = N'Відкрите')
    BEGIN
        THROW 50033, N'Додавати страви можна тільки у відкрите замовлення', 1
    END
    IF NOT EXISTS (SELECT 1 FROM Dish WHERE DishId = @DishId AND IsAvailable = 1)
    BEGIN
        THROW 50034, N'Цієї страви немає в меню або вона зараз недоступна', 1
    END

    DECLARE @Price DECIMAL(10, 2)
    SELECT @Price = Price FROM Dish WHERE DishId = @DishId

    BEGIN TRY
        BEGIN TRANSACTION

        INSERT INTO OrderDetails (OrderId, DishId, Quantity, UnitPrice, Comment)
        VALUES (@OrderId, @DishId, @Quantity, @Price, @Comment)

        SET @OrderDetailId = SCOPE_IDENTITY()

        UPDATE i
        SET i.StockQuantity = i.StockQuantity - rc.Quantity * @Quantity
        FROM Ingredient i
        JOIN RecipeContents rc ON rc.IngredientId = i.IngredientId
        JOIN Recipe r ON r.RecipeId = rc.RecipeId
        WHERE r.DishId = @DishId

        COMMIT TRANSACTION
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
        BEGIN
            ROLLBACK TRANSACTION
        END
        BEGIN
            THROW
        END
    END CATCH
END
GO
