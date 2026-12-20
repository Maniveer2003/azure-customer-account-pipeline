# Customer Account Analysis: Azure Data Pipeline

An end-to-end Azure data engineering project. Five CSV files from a backend team's storage account are copied into a data lake, cleaned and typed into Delta tables, joined into a business table, and loaded into Azure SQL Database with **SCD Type 1 (upsert)** logic. A Power BI report sits on top. All secrets are held in **Azure Key Vault**, and every Data Factory object is version-controlled in this repository through **ADF Git integration**.

![Architecture](architecture/architecture.png)

## Tech stack

| Area | Service |
|---|---|
| Orchestration and transformation | Azure Data Factory (pipelines, Copy activity, Mapping Data Flows) |
| Storage | Azure Blob Storage (source), Azure Data Lake Storage Gen2 (bronze / silver / gold) |
| File formats | CSV (bronze), Delta Lake (silver, gold) |
| Serving | Azure SQL Database |
| Security | Azure Key Vault, ADF system-assigned managed identity, Azure RBAC |
| Reporting | Power BI |
| Source control | GitHub (ADF Git integration) |

## Data

Five related banking files from the Kaggle [AI Bank Dataset](https://www.kaggle.com/datasets/varunkumari/ai-bank-dataset):

```
customers (87) ──< accounts (100) ──< transactions (100)
customers (87) ──< loans (100)    ──< loan_payments (100)
```

Profiling found a truncated customers file and 12 orphan records per table. Full findings and decisions: [docs/data_quality_report.md](docs/data_quality_report.md).

## Pipeline

| Step | ADF object | What it does | Why |
|---|---|---|---|
| 1. Ingest | `PL_01_Ingest_Bronze` | ForEach over a `fileList` parameter; one Copy activity moves each CSV from the backend account to `bronze/<table>/` | Keeps an untouched copy of the source, so silver can be rebuilt without asking the backend team again |
| 2. Clean | `DF_02_Bronze_To_Silver` | Per file: read every column as string, drop null keys, de-duplicate on the key, cast explicit types, default missing values, remove orphan records with Exists, write Delta | Explicit types avoid inferSchema guesses; Delta gives ACID writes and schema enforcement |
| 3. Transform | `DF_03_Silver_To_Gold` | Inner join accounts to customers, add `full_name` and `last_updated`, write Delta `gold/customer_accounts` | One denormalised, report-ready table at the grain of one row per account |
| 4. Load | `DF_04_Gold_To_SQL` | Alter Row "Upsert if true()", SQL sink with Allow upsert on key `account_id` | SCD-1: changed rows are overwritten, new rows inserted, reruns never duplicate |
| Orchestrate | `PL_00_Master` | Execute Pipeline x4 in sequence, passing parameters down | One click runs everything; config changes need no code edits |

### Dynamic parameters

- Pipeline: `fileList` (array of files to ingest), `sqlSchema`, `sqlTable`
- Dataset: `fileName`, `container`, `folder`, `schemaName`, `tableName`
- Expressions: `@item()`, `@replace(item(), '.csv', '')`, `@pipeline().parameters.sqlTable`

### Security

No credential is stored in Data Factory or in this repository. Linked services reference Key Vault secrets (`backend-storage-connstr`, `adls-account-key`, `sql-admin-password`). Data Factory reads them with its managed identity, which holds the **Key Vault Secrets User** role.

## SCD Type 1 test

| Check | Before | After rerun |
|---|---|---|
| Rows in `dbo.customer_accounts` | 88 | 89 |
| Account 1 balance | 1,000.50 | 99,999.99 (updated in place) |
| Account 101 | not present | inserted (customer 50, Savings, 5,000.00) |
| Duplicate keys | 0 | 0 |

The test input is [data/test/accounts.csv](data/test/accounts.csv). Queries: [sql/02_validation_queries.sql](sql/02_validation_queries.sql). Evidence: [screenshots/](screenshots/).

## Insights (initial load, 88 accounts)

- Total balance is **291,231.00** across 88 accounts; the average is **3,309.44**.
- **Checking** accounts hold **92%** of all money (268,112.50 across 49 accounts). **Savings** holds 23,118.50 across 39 accounts, an average of about 593 per account.
- **Ontario** has 70 of the 88 accounts (80%).
- The largest balance is account 100 (Evelyn Barnes, 10,100.00).
- 12 of the 100 source accounts (7,481.25, or 2.5% of the original balance) could not be linked to a customer and were excluded.

## Repository structure

```
├── adf/                     Data Factory JSON, committed automatically by ADF Git integration
├── architecture/            Architecture diagram (PNG, plus .drawio for Lucidchart / draw.io)
├── data/raw/                The five source CSVs
├── data/test/               Modified accounts.csv for the upsert test
├── docs/                    Data quality report
├── powerbi/                 Customer_Account_Analysis.pbix
├── screenshots/             Evidence for each step
└── sql/                     Table DDL and validation queries
```

## How to reproduce

1. Create the resources: resource group, Blob storage account with a `backend` container, ADLS Gen2 account with `bronze`, `silver` and `gold` containers, Data Factory, Key Vault (RBAC model) and Azure SQL Database.
2. Upload `data/raw/*.csv` to the `backend` container.
3. Add the three secrets to Key Vault and grant the factory's managed identity **Key Vault Secrets User**.
4. In Data Factory, connect Git to this repository (root folder `/adf`). The pipelines, data flows, datasets and linked services load automatically.
5. Run `sql/01_create_table.sql`, then trigger `PL_00_Master`.

## What I learned

- **Medallion architecture:** separating raw, clean and business-ready data makes pipelines debuggable and rebuildable.
- **Explicit schemas beat inference:** reading as string and casting deliberately avoids silent errors (lost leading zeros, misread dates, float money).
- **Delta Lake:** Parquet plus a transaction log gives ACID writes, schema enforcement and safe overwrites on a data lake.
- **Referential integrity in a lake:** orphan removal has to cascade (a transaction on an orphan account is also an orphan).
- **Idempotent loads:** truncate-and-reload in the lake plus upsert by key in SQL means the pipeline can run any number of times with the same result.
- **Secrets management:** Key Vault plus managed identity removes passwords from code entirely.
- **Source control for low-code tools:** ADF Git integration turns visual pipelines into reviewable JSON with full history.
