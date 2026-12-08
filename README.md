# Financial FX Rate Data Pipeline (IDMC + Snowflake + dbt)

End-to-end modern data engineering pipeline ingesting daily foreign exchange (FX) rates into **Snowflake** and transforming them into analytics-ready incremental marts using **dbt**.

## Architecture

![Pipeline Architecture](architecture.png)

## Tech Stack
* **Ingestion:** Informatica IDMC (REST V2 Connector / Swagger specification)
* **Cloud Data Warehouse:** Snowflake (`BANKING_DW` database, `RAW` & `ANALYTICS` schemas)
* **Transformation & Data Quality:** dbt Cloud / dbt Core (Incremental MERGE models, automated `schema.yml` tests)
* **Version Control:** GitHub

## Repository Structure
* `snowflake_ddl/` – Snowflake warehouse, database, schema, and landing table DDL scripts.
* `models/staging/` – Staging views (`stg_fx_rates.sql`) standardizing currency codes and data types, paired with `schema.yml` source definitions and `not_null` data quality checks.
* `models/marts/` – Incremental fact table (`fct_daily_fx_rates.sql`) using `is_incremental()` and composite unique keys (`RATE_DATE`, `BASE_CURRENCY`, `TARGET_CURRENCY`) to process delta loads efficiently.

## Key Engineering Highlights
* **Incremental Delta Processing:** Implemented `is_incremental()` merge logic in `fct_daily_fx_rates` to process only newly loaded records rather than rebuilding historical datasets.
* **Automated Data Quality Gates:** Enforced `not_null` assertions on critical financial attributes (`RATE_DATE`, `EXCHANGE_RATE`) via `dbt test` prior to downstream reporting.
* **Modular ELT Lineage:** Separated raw landing tables (`RAW`) from cleansed staging views and dimensional/fact marts (`ANALYTICS`) using dbt `source()` and `ref()` macros.
