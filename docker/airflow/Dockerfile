# syntax=docker/dockerfile:1.7

FROM apache/airflow:3.4.1-python3.12

ARG AIRFLOW_VERSION=3.4.1
ARG PYTHON_VERSION=3.12

# Stay explicitly on the non-root airflow user (UID 50000, GID 0)
USER 50000:0

COPY --chown=50000:0 docker/airflow/pyproject.toml /opt/airflow/pyproject.toml

RUN --mount=from=ghcr.io/astral-sh/uv:0.5,source=/uv,target=/bin/uv \
    --mount=type=cache,target=/home/airflow/.cache/uv,uid=50000,gid=0 \
    uv pip install \
      --python /usr/local/bin/python \
      --prefix /home/airflow/.local \
      --constraint "https://raw.githubusercontent.com/apache/airflow/constraints-${AIRFLOW_VERSION}/constraints-${PYTHON_VERSION}.txt" \
      -r /opt/airflow/pyproject.toml
