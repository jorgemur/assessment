# Ebury Data Pipeline

Containerized data pipeline using **Airflow 3.4.1**, **PostgreSQL 16**, and **dbt 1.8** (distroless).

## How It Works

1. **PostgreSQL** (`postgres:16-alpine`) hosts the `airflow` DB and the `warehouse` DB (`raw`, `staging`, `marts` schemas).
2. **Airflow** (`apache/airflow:3.4.1`, `LocalExecutor`) runs `customer_transactions_pipeline`:
   - `ingest_raw_transactions`: loads `data/customer_transactions.csv` into `raw.customer_transactions` via `PostgresHook.copy_expert`.
   - `dbt_build`: triggers `ebury-dbt:latest` (`gcr.io/distroless/python3-debian12:nonroot`) via `DockerOperator` to run `dbt build` (unit tests, models, and data tests).

## Structure

```text
.
├── docker-compose.yml
├── .env.example
├── .pre-commit-config.yaml
├── data/
│   └── customer_transactions.csv
├── docker/
│   ├── airflow/            # Extended Airflow 3.4.1 Dockerfile + pyproject.toml
│   ├── dbt/                # Multi-stage distroless dbt Dockerfile + pyproject.toml
│   └── postgres/init/      # 01_init_warehouse.sh
├── airflow/dags/
│   └── customer_transactions_pipeline.py
└── dbt/
    ├── dbt_project.yml
    ├── profiles.yml
    ├── packages.yml
    ├── macros/
    ├── models/
    │   ├── sources/        # raw_customer_transactions.yml
    │   ├── staging/        # stg_customer_transactions (.sql + .yml)
    │   └── marts/          # dim_product, fct_transaction_orders, rpt_*
    └── tests/
```

## Quickstart

```bash
cp .env.example .env
docker compose up --build -d
```

Open the Airflow UI at `http://localhost:8080` (`airflow` / `airflow`) and trigger **`customer_transactions_pipeline`**.

*(On Linux, set `DOCKER_GID=$(stat -c '%g' /var/run/docker.sock)` in `.env` before starting.)*

## Making Changes in dbt & Re-running

Rebuild the `ebury-dbt:latest` image after editing models, macros, or tests:

```bash
# 1. Rebuild the dbt image
docker compose build dbt

# 2. Run models + unit tests + data tests
docker compose run --rm dbt build

# Full refresh (needed if changing columns on incremental fct_transaction_orders)
docker compose run --rm dbt build --full-refresh

# Run unit tests only
docker compose run --rm dbt test --select test_type:unit
```

Airflow's `dbt_build` task automatically picks up the newly built `ebury-dbt:latest` image on the next DAG run.

## Pre-commit

```bash
pip install pre-commit
pre-commit install
pre-commit run --all-files
```
