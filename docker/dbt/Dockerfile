# =============================================================================
# Stage 1: Builder (Debian 12 / Python 3.11 — matches distroless python3 ABI)
# =============================================================================
FROM python:3.11-slim-bookworm AS builder

ENV PYTHONDONTWRITEBYTECODE=1 \
    UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy

WORKDIR /build

COPY docker/dbt/pyproject.toml ./pyproject.toml

RUN --mount=from=ghcr.io/astral-sh/uv:0.5,source=/uv,target=/bin/uv \
    --mount=type=cache,target=/root/.cache/uv \
    uv pip install --python /usr/local/bin/python3.11 \
      --target=/opt/dbt-packages \
      -r pyproject.toml

# Copy dbt project and install dbt packages (e.g. dbt_utils) at build time
COPY dbt /build/dbt
RUN PYTHONPATH=/opt/dbt-packages \
    DBT_PROFILES_DIR=/build/dbt \
    DBT_LOG_PATH=/tmp/dbt_logs \
    DBT_TARGET_PATH=/tmp/dbt_target \
    DBT_SEND_ANONYMOUS_USAGE_STATS=false \
    /usr/local/bin/python3.11 -m dbt.cli.main deps --project-dir /build/dbt

# =============================================================================
# Stage 2: Runtime
# =============================================================================
FROM gcr.io/distroless/python3-debian12:nonroot

ENV PYTHONPATH=/opt/dbt-packages \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    DBT_PROFILES_DIR=/app \
    DBT_LOG_PATH=/tmp/dbt_logs \
    DBT_TARGET_PATH=/tmp/dbt_target \
    DBT_SEND_ANONYMOUS_USAGE_STATS=false \
    HOME=/tmp

WORKDIR /app

COPY --from=builder --chown=65532:65532 /opt/dbt-packages /opt/dbt-packages
COPY --from=builder --chown=65532:65532 /build/dbt /app

# Explicit non-root user
USER 65532:65532

ENTRYPOINT ["/usr/bin/python3", "-m", "dbt.cli.main"]
CMD ["--version"]
