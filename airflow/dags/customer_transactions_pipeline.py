"""Airflow 3 DAG: ingest customer_transactions.csv via PostgresHook.copy_expert and run distroless dbt build."""

from __future__ import annotations

import logging
import os
from datetime import datetime, timedelta, timezone
from pathlib import Path

from airflow.providers.docker.operators.docker import DockerOperator
from airflow.providers.postgres.hooks.postgres import PostgresHook
from airflow.sdk import dag, task

logger = logging.getLogger("airflow.task")

CSV_PATH = "/opt/airflow/data/customer_transactions.csv"


def on_task_failure(context: dict) -> None:
    """Structured failure notification hook."""
    ti = context.get("task_instance")
    dag_run = context.get("dag_run")
    exception = context.get("exception")
    logger.error(
        "PIPELINE ALERT | dag=%s | task=%s | run_id=%s | error=%s",
        dag_run.dag_id if dag_run else "unknown",
        ti.task_id if ti else "unknown",
        dag_run.run_id if dag_run else "unknown",
        exception,
    )


@dag(
    dag_id="customer_transactions_pipeline",
    description="Ingest data.",
    schedule="@daily",
    start_date=datetime(2025, 1, 1, tzinfo=timezone.utc),
    catchup=False,
    max_active_runs=1,
    tags=["ebury", "postgres", "dbt", "distroless"],
    default_args={
        "owner": "data-platform",
        "retries": 2,
        "retry_delay": timedelta(minutes=1),
        "on_failure_callback": on_task_failure,
    },
)
def customer_transactions_pipeline() -> None:
    @task()
    def ingest_raw_transactions() -> None:
        if not Path(CSV_PATH).is_file():
            raise FileNotFoundError(f"Expected local CSV at {CSV_PATH}")

        hook = PostgresHook(postgres_conn_id="warehouse_postgres")
        hook.run("TRUNCATE TABLE raw.customer_transactions;")
        hook.copy_expert(
            sql=(
                "COPY raw.customer_transactions ("
                "transaction_id, customer_id, transaction_date, product_id, "
                "product_name, quantity, price, tax"
                ") FROM STDIN WITH (FORMAT csv, HEADER true, NULL '')"
            ),
            filename=CSV_PATH,
        )
        logger.info("Loaded %s into raw.customer_transactions via COPY.", CSV_PATH)

    dbt_build = DockerOperator(
        task_id="dbt_build",
        image=os.environ.get("DBT_IMAGE", "ebury-dbt:latest"),
        command=["build"],
        docker_url="unix://var/run/docker.sock",
        network_mode=os.environ.get("DOCKER_NETWORK", "ebury-net"),
        auto_remove="success",
        mount_tmp_dir=False,
        user="65532:65532",
        environment={
            "WAREHOUSE_HOST": os.environ.get("WAREHOUSE_HOST", "postgres"),
            "WAREHOUSE_PORT": os.environ.get("WAREHOUSE_PORT", "5432"),
            "WAREHOUSE_DB": os.environ.get("WAREHOUSE_DB", "warehouse"),
            "WAREHOUSE_USER": os.environ.get("WAREHOUSE_USER", "warehouse_user"),
            "WAREHOUSE_PASSWORD": os.environ.get(
                "WAREHOUSE_PASSWORD", "warehouse_pass"
            ),
        },
    )

    ingest_raw_transactions() >> dbt_build


customer_transactions_pipeline()
