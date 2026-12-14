USE RealEstateAgency;
GO

ALTER TABLE dbo.listings ADD
    valid_from DATETIME2 GENERATED ALWAYS AS ROW START HIDDEN
        CONSTRAINT df_listings_valid_from DEFAULT SYSUTCDATETIME(),
    valid_to   DATETIME2 GENERATED ALWAYS AS ROW END HIDDEN
        CONSTRAINT df_listings_valid_to DEFAULT CONVERT(DATETIME2, '9999-12-31 23:59:59.9999999'),
    PERIOD FOR SYSTEM_TIME (valid_from, valid_to);
GO
ALTER TABLE dbo.listings
    SET (SYSTEM_VERSIONING = ON (HISTORY_TABLE = dbo.listings_history));
GO

ALTER TABLE dbo.employees ADD
    valid_from DATETIME2 GENERATED ALWAYS AS ROW START HIDDEN
        CONSTRAINT df_employees_valid_from DEFAULT SYSUTCDATETIME(),
    valid_to   DATETIME2 GENERATED ALWAYS AS ROW END HIDDEN
        CONSTRAINT df_employees_valid_to DEFAULT CONVERT(DATETIME2, '9999-12-31 23:59:59.9999999'),
    PERIOD FOR SYSTEM_TIME (valid_from, valid_to);
GO
ALTER TABLE dbo.employees
    SET (SYSTEM_VERSIONING = ON (HISTORY_TABLE = dbo.employees_history));
GO

UPDATE dbo.listings  SET price = 129000.00 WHERE listing_id = 3;
UPDATE dbo.listings  SET price = 125000.00 WHERE listing_id = 3;
UPDATE dbo.employees SET commission_rate = 4.00 WHERE employee_id = 1;
GO

SELECT listing_id, price, status_id, valid_from, valid_to
FROM dbo.listings FOR SYSTEM_TIME ALL
WHERE listing_id = 3
ORDER BY valid_from;

SELECT listing_id, price, status_id
FROM dbo.listings FOR SYSTEM_TIME AS OF '2026-12-31 12:00:00'
WHERE listing_id = 3;

SELECT listing_id, price, valid_from, valid_to
FROM dbo.listings FOR SYSTEM_TIME BETWEEN '2026-12-01' AND '2026-12-31'
WHERE listing_id = 3;
GO