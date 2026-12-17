#!/bin/sh
set -eu

psql -v ON_ERROR_STOP=1 --username "${POSTGRES_USER}" --dbname "${POSTGRES_DB}" <<-EOSQL
    DO \$\$
    BEGIN
        IF NOT EXISTS (SELECT FROM pg_catalog.pg_roles WHERE rolname = '${WAREHOUSE_USER}') THEN
            CREATE ROLE ${WAREHOUSE_USER} LOGIN PASSWORD '${WAREHOUSE_PASSWORD}';
        END IF;
    END
    \$\$;

    SELECT 'CREATE DATABASE ${WAREHOUSE_DB} OWNER ${WAREHOUSE_USER}'
    WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = '${WAREHOUSE_DB}')\gexec
EOSQL

psql -v ON_ERROR_STOP=1 --username "${POSTGRES_USER}" --dbname "${WAREHOUSE_DB}" <<-EOSQL

    CREATE SCHEMA IF NOT EXISTS raw AUTHORIZATION ${WAREHOUSE_USER};
    CREATE SCHEMA IF NOT EXISTS staging AUTHORIZATION ${WAREHOUSE_USER};
    CREATE SCHEMA IF NOT EXISTS marts AUTHORIZATION ${WAREHOUSE_USER};

    CREATE TABLE IF NOT EXISTS raw.customer_transactions (
        transaction_id    TEXT,
        customer_id       TEXT,
        transaction_date  TEXT,
        product_id        TEXT,
        product_name      TEXT,
        quantity          TEXT,
        price             TEXT,
        tax               TEXT,
        _ingested_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
    );
    ALTER TABLE raw.customer_transactions OWNER TO ${WAREHOUSE_USER};
EOSQL
