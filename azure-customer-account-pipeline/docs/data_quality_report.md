# Data quality report (bronze layer)

Profiled before building the pipeline, so every cleaning rule in `DF_02_Bronze_To_Silver` answers a real problem in the data.

## Files received

| File | Rows | Columns | Primary key | Issues found |
|---|---|---|---|---|
| accounts.csv | 100 | account_id, customer_id, account_type, balance | account_id | 12 accounts point to customers 88–99, which do not exist |
| customers.csv | 87 | customer_id, first_name, last_name, address, city, state, zip | customer_id | **File is truncated.** The last row (customer 87) stops after `city`: state and zip are missing and there is no final line break |
| loans.csv | 100 | loan_id, customer_id, loan_amount, interest_rate, loan_term | loan_id | 12 loans point to customers 88–99, which do not exist |
| loan_payments.csv | 100 | payment_id, loan_id, payment_date, payment_amount | payment_id | 12 payments belong to the orphan loans above |
| transactions.csv | 100 | transaction_id, account_id, transaction_date, transaction_amount, transaction_type | transaction_id | 12 transactions belong to the orphan accounts above |

All files are UTF-8 without a BOM, comma-delimited, with Windows (CRLF) line endings.

## Checks that passed

- No null or empty primary keys in any file.
- No duplicate primary keys and no exact duplicate rows.
- All dates are ISO format `yyyy-MM-dd` and valid (2024-02-29 is a real leap day).
- No zero or negative amounts.
- `account_type` has exactly 2 values (Savings, Checking); `transaction_type` has 2 (Deposit, Withdrawal).
- `interest_rate` ranges 3.0–6.5, stored as a percentage.
- Customers 12 and 21 each own 2 accounts. That is valid (one-to-many), not a duplicate.

## Hanging (orphan) records

A record is "hanging" when its foreign key points to a row that does not exist. Removal cascades down the relationships:

```
customers ──< accounts ──< transactions
customers ──< loans    ──< loan_payments
```

| Table | Removed ids | Reason |
|---|---|---|
| accounts | 7, 10, 17, 23, 27, 37, 47, 57, 67, 77, 87, 97 | customer_id not in customers |
| loans | 7, 10, 17, 23, 27, 37, 47, 57, 67, 77, 87, 97 | customer_id not in customers |
| transactions | 6, 8, 15, 22, 28, 36, 49, 52, 57, 72, 73, 91 | account_id is an orphan account |
| loan_payments | 2, 3, 16, 19, 26, 36, 46, 56, 66, 76, 86, 96 | loan_id is an orphan loan |

## Decisions

| Issue | Decision | Why |
|---|---|---|
| Customer 87 missing state and zip | **Keep** the row, set state and zip to `Unknown` | Its key and name are valid, and account 73 belongs to this customer. Dropping it would create a new orphan |
| Orphan accounts, loans, transactions, payments | **Remove** in silver with Exists transformations | They cannot be joined or reported correctly |
| zip | Keep as **text** | Canadian postal codes (e.g. M4B1B3) contain letters |

## Expected row counts (use these to verify each run)

| Layer | customers | accounts | loans | transactions | loan_payments |
|---|---|---|---|---|---|
| Bronze (raw) | 87 | 100 | 100 | 100 | 100 |
| Silver (clean) | 87 | 88 | 88 | 88 | 88 |

| Gold / SQL | Rows | Total balance |
|---|---|---|
| Initial load | 88 | 291,231.00 |
| After the upsert test | 89 | 395,230.49 |
