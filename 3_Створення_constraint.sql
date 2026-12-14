USE RealEstateAgency;
GO

ALTER TABLE dbo.clients ADD CONSTRAINT chk_clients_last_name_letters
    CHECK (LEN(last_name) >= 2 AND last_name NOT LIKE N'%[^a-zA-Zа-яА-ЯіІїЇєЄґҐ''’ʼ -]%');
ALTER TABLE dbo.clients ADD CONSTRAINT chk_clients_first_name_letters
    CHECK (LEN(first_name) >= 2 AND first_name NOT LIKE N'%[^a-zA-Zа-яА-ЯіІїЇєЄґҐ''’ʼ -]%');
ALTER TABLE dbo.clients ADD CONSTRAINT chk_clients_middle_name_letters
    CHECK (middle_name IS NULL OR middle_name NOT LIKE N'%[^a-zA-Zа-яА-ЯіІїЇєЄґҐ''’ʼ -]%');
ALTER TABLE dbo.employees ADD CONSTRAINT chk_employees_last_name_letters
    CHECK (LEN(last_name) >= 2 AND last_name NOT LIKE N'%[^a-zA-Zа-яА-ЯіІїЇєЄґҐ''’ʼ -]%');
ALTER TABLE dbo.employees ADD CONSTRAINT chk_employees_first_name_letters
    CHECK (LEN(first_name) >= 2 AND first_name NOT LIKE N'%[^a-zA-Zа-яА-ЯіІїЇєЄґҐ''’ʼ -]%');

ALTER TABLE dbo.clients ADD CONSTRAINT chk_clients_phone_format
    CHECK (phone LIKE '+380[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]');
ALTER TABLE dbo.employees ADD CONSTRAINT chk_employees_phone_format
    CHECK (phone LIKE '+380[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]');
ALTER TABLE dbo.branches ADD CONSTRAINT chk_branches_phone_format
    CHECK (phone LIKE '+380[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]');
ALTER TABLE dbo.clients   ADD CONSTRAINT uq_clients_phone   UNIQUE (phone);
ALTER TABLE dbo.employees ADD CONSTRAINT uq_employees_phone UNIQUE (phone);
ALTER TABLE dbo.employees ADD CONSTRAINT uq_employees_email UNIQUE (email);
ALTER TABLE dbo.employees ADD CONSTRAINT chk_employees_email_format
    CHECK (email LIKE '%_@_%._%');

ALTER TABLE dbo.clients ADD CONSTRAINT chk_clients_role
    CHECK (client_role IN (N'Власник', N'Покупець', N'Орендар'));
ALTER TABLE dbo.listings ADD CONSTRAINT chk_listings_deal_type
    CHECK (deal_type IN (N'Продаж', N'Оренда'));
ALTER TABLE dbo.payments ADD CONSTRAINT chk_payments_type
    CHECK (payment_type IN (N'Завдаток', N'Оплата угоди', N'Орендна плата', N'Комісія агенції'));

ALTER TABLE dbo.employees  ADD CONSTRAINT chk_employees_commission_range CHECK (commission_rate BETWEEN 0 AND 100);
ALTER TABLE dbo.clients    ADD CONSTRAINT chk_clients_budget_positive    CHECK (budget IS NULL OR budget > 0);
ALTER TABLE dbo.properties ADD CONSTRAINT chk_properties_area_positive   CHECK (total_area > 0);
ALTER TABLE dbo.properties ADD CONSTRAINT chk_properties_rooms_positive  CHECK (rooms > 0);
ALTER TABLE dbo.properties ADD CONSTRAINT chk_properties_floor_non_negative CHECK (floor_number >= 0);
ALTER TABLE dbo.listings   ADD CONSTRAINT chk_listings_price_positive    CHECK (price > 0);
ALTER TABLE dbo.deals      ADD CONSTRAINT chk_deals_amount_positive      CHECK (deal_amount > 0);
ALTER TABLE dbo.deals      ADD CONSTRAINT chk_deals_commission_range
    CHECK (commission_amount >= 0 AND commission_amount <= deal_amount);
ALTER TABLE dbo.deals      ADD CONSTRAINT chk_deals_lease_dates
    CHECK (lease_end IS NULL OR (lease_start IS NOT NULL AND lease_end > lease_start));
ALTER TABLE dbo.payments   ADD CONSTRAINT chk_payments_amount_positive   CHECK (amount > 0);
GO