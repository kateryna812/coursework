USE master;
GO
IF DB_ID(N'RealEstateAgency') IS NOT NULL
BEGIN
    ALTER DATABASE RealEstateAgency SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE RealEstateAgency;
END
GO
CREATE DATABASE RealEstateAgency;
GO
USE RealEstateAgency;
GO

CREATE TABLE dbo.positions (
    position_id   INT IDENTITY(1,1) CONSTRAINT pk_positions PRIMARY KEY,
    position_name NVARCHAR(80) NOT NULL CONSTRAINT uq_positions_name UNIQUE
);

CREATE TABLE dbo.property_types (
    property_type_id INT IDENTITY(1,1) CONSTRAINT pk_property_types PRIMARY KEY,
    type_name        NVARCHAR(50) NOT NULL CONSTRAINT uq_property_types_name UNIQUE
);

CREATE TABLE dbo.listing_statuses (
    status_id   INT IDENTITY(1,1) CONSTRAINT pk_listing_statuses PRIMARY KEY,
    status_name NVARCHAR(40) NOT NULL CONSTRAINT uq_listing_statuses_name UNIQUE
);

CREATE TABLE dbo.viewing_statuses (
    status_id   INT IDENTITY(1,1) CONSTRAINT pk_viewing_statuses PRIMARY KEY,
    status_name NVARCHAR(40) NOT NULL CONSTRAINT uq_viewing_statuses_name UNIQUE
);

CREATE TABLE dbo.deal_statuses (
    status_id   INT IDENTITY(1,1) CONSTRAINT pk_deal_statuses PRIMARY KEY,
    status_name NVARCHAR(40) NOT NULL CONSTRAINT uq_deal_statuses_name UNIQUE
);

CREATE TABLE dbo.payment_methods (
    payment_method_id INT IDENTITY(1,1) CONSTRAINT pk_payment_methods PRIMARY KEY,
    method_name       NVARCHAR(40) NOT NULL CONSTRAINT uq_payment_methods_name UNIQUE
);
GO

CREATE TABLE dbo.branches (
    branch_id   INT IDENTITY(1,1) CONSTRAINT pk_branches PRIMARY KEY,
    branch_name NVARCHAR(100) NOT NULL,
    city        NVARCHAR(80)  NOT NULL,
    address     NVARCHAR(200) NOT NULL,
    phone       VARCHAR(13)   NOT NULL
);

CREATE TABLE dbo.employees (
    employee_id     INT IDENTITY(1,1) CONSTRAINT pk_employees PRIMARY KEY,
    branch_id       INT NOT NULL,
    position_id     INT NOT NULL,
    last_name       NVARCHAR(50) NOT NULL,
    first_name      NVARCHAR(50) NOT NULL,
    middle_name     NVARCHAR(50) NULL,
    phone           VARCHAR(13)  NOT NULL,
    email           VARCHAR(120) NOT NULL,
    hire_date       DATE NOT NULL,
    commission_rate DECIMAL(5,2) NOT NULL CONSTRAINT df_employees_commission DEFAULT 3.00,
    CONSTRAINT fk_employees_branch   FOREIGN KEY (branch_id)   REFERENCES dbo.branches (branch_id),
    CONSTRAINT fk_employees_position FOREIGN KEY (position_id) REFERENCES dbo.positions (position_id)
);

CREATE TABLE dbo.clients (
    client_id   INT IDENTITY(1,1) CONSTRAINT pk_clients PRIMARY KEY,
    last_name   NVARCHAR(50) NOT NULL,
    first_name  NVARCHAR(50) NOT NULL,
    middle_name NVARCHAR(50) NULL,
    phone       VARCHAR(13)  NOT NULL,
    email       VARCHAR(120) NULL,
    client_role NVARCHAR(20) NOT NULL,
    budget      DECIMAL(12,2) NULL,
    notes       NVARCHAR(500) NULL
);

CREATE TABLE dbo.properties (
    property_id      INT IDENTITY(1,1) CONSTRAINT pk_properties PRIMARY KEY,
    owner_id         INT NOT NULL,
    property_type_id INT NOT NULL,
    city             NVARCHAR(80)  NOT NULL,
    district         NVARCHAR(80)  NOT NULL,
    address          NVARCHAR(200) NOT NULL,
    total_area       DECIMAL(8,2)  NOT NULL,
    rooms            INT NOT NULL,
    floor_number     INT NOT NULL,
    description      NVARCHAR(1000) NULL,
    CONSTRAINT fk_properties_owner FOREIGN KEY (owner_id) REFERENCES dbo.clients (client_id),
    CONSTRAINT fk_properties_type  FOREIGN KEY (property_type_id) REFERENCES dbo.property_types (property_type_id)
);

CREATE TABLE dbo.listings (
    listing_id  INT IDENTITY(1,1) CONSTRAINT pk_listings PRIMARY KEY,
    property_id INT NOT NULL,
    employee_id INT NOT NULL,
    deal_type   NVARCHAR(10)  NOT NULL,
    price       DECIMAL(12,2) NOT NULL,
    created_at  DATE NOT NULL CONSTRAINT df_listings_created DEFAULT CAST(GETDATE() AS DATE),
    status_id   INT  NOT NULL CONSTRAINT df_listings_status DEFAULT 1,
    CONSTRAINT fk_listings_property FOREIGN KEY (property_id) REFERENCES dbo.properties (property_id),
    CONSTRAINT fk_listings_employee FOREIGN KEY (employee_id) REFERENCES dbo.employees (employee_id),
    CONSTRAINT fk_listings_status   FOREIGN KEY (status_id)   REFERENCES dbo.listing_statuses (status_id)
);

CREATE TABLE dbo.viewings (
    viewing_id       INT IDENTITY(1,1) CONSTRAINT pk_viewings PRIMARY KEY,
    listing_id       INT NOT NULL,
    client_id        INT NOT NULL,
    employee_id      INT NOT NULL,
    viewing_datetime DATETIME2(0) NOT NULL,
    status_id        INT NOT NULL CONSTRAINT df_viewings_status DEFAULT 1,
    feedback         NVARCHAR(500) NULL,
    CONSTRAINT fk_viewings_listing  FOREIGN KEY (listing_id)  REFERENCES dbo.listings (listing_id),
    CONSTRAINT fk_viewings_client   FOREIGN KEY (client_id)   REFERENCES dbo.clients (client_id),
    CONSTRAINT fk_viewings_employee FOREIGN KEY (employee_id) REFERENCES dbo.employees (employee_id),
    CONSTRAINT fk_viewings_status   FOREIGN KEY (status_id)   REFERENCES dbo.viewing_statuses (status_id)
);

CREATE TABLE dbo.deals (
    deal_id           INT IDENTITY(1,1) CONSTRAINT pk_deals PRIMARY KEY,
    listing_id        INT NOT NULL,
    client_id         INT NOT NULL,
    employee_id       INT NOT NULL,
    deal_date         DATE NOT NULL CONSTRAINT df_deals_date DEFAULT CAST(GETDATE() AS DATE),
    deal_amount       DECIMAL(12,2) NOT NULL,
    commission_amount DECIMAL(12,2) NOT NULL,
    lease_start       DATE NULL,
    lease_end         DATE NULL,
    status_id         INT NOT NULL CONSTRAINT df_deals_status DEFAULT 1,
    CONSTRAINT fk_deals_listing  FOREIGN KEY (listing_id)  REFERENCES dbo.listings (listing_id),
    CONSTRAINT fk_deals_client   FOREIGN KEY (client_id)   REFERENCES dbo.clients (client_id),
    CONSTRAINT fk_deals_employee FOREIGN KEY (employee_id) REFERENCES dbo.employees (employee_id),
    CONSTRAINT fk_deals_status   FOREIGN KEY (status_id)   REFERENCES dbo.deal_statuses (status_id)
);

CREATE TABLE dbo.payments (
    payment_id        INT IDENTITY(1,1) CONSTRAINT pk_payments PRIMARY KEY,
    deal_id           INT NOT NULL,
    payment_date      DATE NOT NULL CONSTRAINT df_payments_date DEFAULT CAST(GETDATE() AS DATE),
    amount            DECIMAL(12,2) NOT NULL,
    payment_type      NVARCHAR(30)  NOT NULL,
    payment_method_id INT NOT NULL,
    CONSTRAINT fk_payments_deal   FOREIGN KEY (deal_id) REFERENCES dbo.deals (deal_id),
    CONSTRAINT fk_payments_method FOREIGN KEY (payment_method_id) REFERENCES dbo.payment_methods (payment_method_id)
);
GO

CREATE UNIQUE NONCLUSTERED INDEX uq_deals_listing_active
    ON dbo.deals (listing_id)
    WHERE status_id <> 3;
GO