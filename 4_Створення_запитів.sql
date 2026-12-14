USE RealEstateAgency;
GO

SELECT
    c.client_id,
    c.last_name + N' ' + c.first_name AS client_name,
    c.phone,
    p.address,
    COUNT(*)                AS viewings_count,
    MAX(v.viewing_datetime) AS last_viewing
FROM dbo.clients AS c
JOIN dbo.viewings   AS v ON c.client_id = v.client_id
JOIN dbo.listings   AS l ON v.listing_id = l.listing_id
JOIN dbo.properties AS p ON l.property_id = p.property_id
WHERE l.listing_id = 1
GROUP BY c.client_id, c.last_name, c.first_name, c.phone, p.address
ORDER BY last_viewing;

SELECT
    v.viewing_datetime,
    p.address,
    c.last_name + N' ' + c.first_name AS client_name,
    e.last_name + N' ' + e.first_name AS realtor,
    vs.status_name
FROM dbo.viewings AS v
JOIN dbo.listings         AS l  ON v.listing_id = l.listing_id
JOIN dbo.properties       AS p  ON l.property_id = p.property_id
JOIN dbo.clients          AS c  ON v.client_id = c.client_id
JOIN dbo.employees        AS e  ON v.employee_id = e.employee_id
JOIN dbo.viewing_statuses AS vs ON v.status_id = vs.status_id
WHERE v.viewing_datetime >= '2026-11-01'
  AND v.viewing_datetime <  '2026-12-01'
ORDER BY v.viewing_datetime;

SELECT
    l.listing_id,
    pt.type_name AS property_type,
    p.address,
    l.price,
    e.last_name + N' ' + e.first_name AS realtor,
    b.branch_name
FROM dbo.listings AS l
JOIN dbo.properties     AS p  ON l.property_id = p.property_id
JOIN dbo.property_types AS pt ON p.property_type_id = pt.property_type_id
JOIN dbo.employees      AS e  ON l.employee_id = e.employee_id
JOIN dbo.branches       AS b  ON e.branch_id = b.branch_id
WHERE l.price > 80000.00
  AND l.status_id = 1
ORDER BY l.price DESC;

SELECT p.property_id, pt.type_name, p.city, p.address, p.total_area, p.rooms
FROM dbo.properties AS p
JOIN dbo.property_types AS pt ON p.property_type_id = pt.property_type_id
WHERE p.total_area > 80.00
ORDER BY p.total_area DESC;

SELECT
    pay.payment_id,
    pay.payment_date,
    pay.amount,
    pay.payment_type,
    pm.method_name,
    d.deal_id,
    p.address,
    e.last_name + N' ' + e.first_name AS realtor
FROM dbo.payments AS pay
JOIN dbo.payment_methods AS pm ON pay.payment_method_id = pm.payment_method_id
JOIN dbo.deals      AS d ON pay.deal_id = d.deal_id
JOIN dbo.listings   AS l ON d.listing_id = l.listing_id
JOIN dbo.properties AS p ON l.property_id = p.property_id
JOIN dbo.employees  AS e ON d.employee_id = e.employee_id
ORDER BY pay.payment_date, pay.payment_id;
GO

CREATE VIEW dbo.vw_active_listings
AS
SELECT
    l.listing_id,
    pt.type_name                      AS property_type,
    p.city,
    p.district,
    p.address,
    p.total_area,
    p.rooms,
    l.deal_type,
    l.price,
    e.last_name + N' ' + e.first_name AS realtor,
    b.branch_name
FROM dbo.listings AS l
JOIN dbo.properties     AS p  ON l.property_id = p.property_id
JOIN dbo.property_types AS pt ON p.property_type_id = pt.property_type_id
JOIN dbo.employees      AS e  ON l.employee_id = e.employee_id
JOIN dbo.branches       AS b  ON e.branch_id = b.branch_id
WHERE l.status_id = 1;
GO

CREATE VIEW dbo.vw_realtor_commission
AS
SELECT
    e.employee_id,
    e.last_name + N' ' + e.first_name   AS realtor,
    b.branch_name,
    COUNT(d.deal_id)                    AS deals_count,
    ISNULL(SUM(d.deal_amount), 0)       AS deals_total,
    ISNULL(SUM(d.commission_amount), 0) AS commission_total
FROM dbo.employees AS e
JOIN dbo.branches  AS b ON e.branch_id = b.branch_id
LEFT JOIN dbo.deals AS d ON d.employee_id = e.employee_id AND d.status_id <> 3
GROUP BY e.employee_id, e.last_name, e.first_name, b.branch_name;
GO

SELECT realtor, branch_name, deals_count, deals_total, commission_total
FROM dbo.vw_realtor_commission
ORDER BY commission_total DESC;

SELECT l.listing_id, p.address, l.price
FROM dbo.listings AS l
JOIN dbo.properties AS p ON l.property_id = p.property_id
WHERE l.status_id = 1
  AND NOT EXISTS (SELECT 1
                  FROM dbo.viewings AS v
                  WHERE v.listing_id = l.listing_id
                    AND v.status_id <> 3);
GO