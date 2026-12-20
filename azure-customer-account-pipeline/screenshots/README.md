# Screenshots

Name each file by phase so the reviewer can follow the order.

| File | Shows |
|---|---|
| P0_resource_group.png | All resources in rg-bank-pipeline |
| P1_keyvault_secrets.png | Secret names (never values) |
| P1_keyvault_iam.png | Key Vault Secrets User for adf-bank-sm |
| P1_linked_services.png | Linked services list |
| P1_linked_service_kv_reference.png | A linked service using a Key Vault secret |
| P1_git_configuration.png | ADF Manage > Git configuration |
| P2_pl01_canvas.png | ForEach + Copy |
| P2_pl01_parameters.png | fileList parameter |
| P2_pl01_run.png | Successful run |
| P2_bronze_container.png | Five folders in bronze |
| P3_df02_canvas.png | All five streams |
| P3_df02_projection_strings.png | Source projection, all string (no inferSchema) |
| P3_df02_derived_column.png | Cast expressions |
| P3_df02_exists.png | Orphan removal |
| P3_silver_container.png | Delta folders with _delta_log |
| P4_df03_canvas.png | Join to gold |
| P5_df04_alter_row.png | Upsert if true() |
| P5_df04_sink_settings.png | Allow upsert, key column account_id |
| P5_sql_initial_load.png | 88 rows |
| P6_sql_before.png | Account 1 and count before the test |
| P6_sql_after.png | Account 1 updated, account 101 inserted, 89 rows |
| P7_master_canvas.png | PL_00_Master |
| P7_monitor_run.png | All four child runs succeeded |
| P8_powerbi_report.png | Report page |
| P9_github_repo.png | This repository with the adf/ folder |
