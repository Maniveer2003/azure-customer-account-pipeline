-- =============================================================
-- Validation queries: run these and screenshot the results
-- =============================================================

-- 1. INITIAL LOAD (after the first full pipeline run)
--    Expected: 88 rows, total balance 291231.00
SELECT COUNT(*)      AS row_count,
       SUM(balance)  AS total_balance
FROM dbo.customer_accounts;

-- 2. No duplicate keys (expected: no rows returned)
SELECT account_id, COUNT(*) AS copies
FROM dbo.customer_accounts
GROUP BY account_id
HAVING COUNT(*) > 1;

-- 3. BEFORE the upsert test: the record we will change
--    Expected: account 1, Christopher Ward, balance 1000.50
SELECT account_id, customer_id, full_name, balance, last_updated
FROM dbo.customer_accounts
WHERE account_id = 1;

-- 4. BEFORE the upsert test: the new record should not exist yet
--    Expected: no rows
SELECT * FROM dbo.customer_accounts WHERE account_id = 101;

-- ---- upload data/test/accounts.csv to the backend container, rerun PL_00_Master ----

-- 5. AFTER: updated record (SCD-1 overwrite)
--    Expected: balance 99999.99 and a newer last_updated
SELECT account_id, customer_id, full_name, balance, last_updated
FROM dbo.customer_accounts
WHERE account_id = 1;

-- 6. AFTER: inserted record
--    Expected: account 101, customer 50 (Evelyn Barnes), Savings, 5000.00
SELECT account_id, customer_id, full_name, account_type, balance, last_updated
FROM dbo.customer_accounts
WHERE account_id = 101;

-- 7. AFTER: count went up by exactly 1
--    Expected: 89 rows, total balance 395230.49
SELECT COUNT(*) AS row_count, SUM(balance) AS total_balance
FROM dbo.customer_accounts;

-- 8. Summary used in the Power BI insights
SELECT account_type,
       COUNT(*)              AS accounts,
       SUM(balance)          AS total_balance,
       CAST(AVG(balance) AS DECIMAL(18,2)) AS avg_balance
FROM dbo.customer_accounts
GROUP BY account_type
ORDER BY total_balance DESC;
