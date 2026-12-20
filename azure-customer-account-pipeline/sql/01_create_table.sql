-- =============================================================
-- Bootcamp Project 1: Customer Account Analysis
-- Target table for the SCD Type 1 upsert (gold -> Azure SQL)
-- Run once in: Azure SQL Database > sqldb-bank > Query editor
-- =============================================================

IF OBJECT_ID('dbo.customer_accounts', 'U') IS NOT NULL
    DROP TABLE dbo.customer_accounts;
GO

CREATE TABLE dbo.customer_accounts (
    account_id    INT            NOT NULL,   -- business key: the upsert matches on this
    customer_id   INT            NOT NULL,
    first_name    NVARCHAR(100)  NULL,
    last_name     NVARCHAR(100)  NULL,
    full_name     NVARCHAR(200)  NULL,
    address       NVARCHAR(255)  NULL,
    city          NVARCHAR(100)  NULL,
    state         NVARCHAR(50)   NULL,       -- Canadian province code, e.g. ON
    zip           NVARCHAR(10)   NULL,       -- postal code, kept as text (e.g. M4B1B3)
    account_type  NVARCHAR(50)   NULL,       -- Savings / Checking
    balance       DECIMAL(18,2)  NULL,       -- money: exact decimal, never FLOAT
    last_updated  DATETIME2      NULL,       -- set by the pipeline (UTC)
    CONSTRAINT PK_customer_accounts PRIMARY KEY (account_id)
);
GO
