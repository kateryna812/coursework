USE RealEstateAgency;
GO

CREATE PROCEDURE dbo.get_listings_by_city_and_budget
    @city      NVARCHAR(80),
    @deal_type NVARCHAR(10),
    @max_price DECIMAL(12,2)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        l.listing_id,
        pt.type_name AS property_type,
        p.district,
        p.address,
        p.total_area,
        p.rooms,
        l.price,
        e.last_name + N' ' + e.first_name AS realtor,
        e.phone AS realtor_phone
    FROM dbo.listings AS l
    JOIN dbo.properties     AS p  ON l.property_id = p.property_id
    JOIN dbo.property_types AS pt ON p.property_type_id = pt.property_type_id
    JOIN dbo.employees      AS e  ON l.employee_id = e.employee_id
    WHERE l.status_id = 1
      AND p.city = @city
      AND l.deal_type = @deal_type
      AND l.price <= @max_price
    ORDER BY l.price ASC;
END;
GO

CREATE PROCEDURE dbo.set_create_deal
    @listing_id  INT,
    @client_id   INT,
    @deal_amount DECIMAL(12,2),
    @lease_start DATE = NULL,
    @lease_end   DATE = NULL,
    @new_deal_id INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @employee_id INT,
                @rate        DECIMAL(5,2),
                @deal_type   NVARCHAR(10);

        SELECT @employee_id = l.employee_id,
               @deal_type   = l.deal_type,
               @rate        = e.commission_rate
        FROM dbo.listings AS l
        JOIN dbo.employees AS e ON l.employee_id = e.employee_id
        WHERE l.listing_id = @listing_id
          AND l.status_id IN (1, 2);

        IF @employee_id IS NULL
            THROW 50001, N'Оголошення не знайдено або воно вже закрите.', 1;

        IF @deal_type = N'Оренда' AND (@lease_start IS NULL OR @lease_end IS NULL)
            THROW 50002, N'Для угоди оренди потрібно вказати строк оренди.', 1;

        INSERT INTO dbo.deals (listing_id, client_id, employee_id, deal_date,
                               deal_amount, commission_amount, lease_start, lease_end, status_id)
        VALUES (@listing_id, @client_id, @employee_id, CAST(GETDATE() AS DATE),
                @deal_amount, ROUND(@deal_amount * @rate / 100, 2), @lease_start, @lease_end, 1);

        SET @new_deal_id = SCOPE_IDENTITY();

        UPDATE dbo.listings
        SET status_id = 3
        WHERE listing_id = @listing_id;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

EXEC dbo.get_listings_by_city_and_budget
     @city = N'Івано-Франківськ', @deal_type = N'Продаж', @max_price = 140000;

DECLARE @id INT;
EXEC dbo.set_create_deal @listing_id = 10, @client_id = 2, @deal_amount = 82000, @new_deal_id = @id OUTPUT;
SELECT @id AS new_deal_id;
SELECT listing_id, status_id FROM dbo.listings WHERE listing_id = 10;
GO