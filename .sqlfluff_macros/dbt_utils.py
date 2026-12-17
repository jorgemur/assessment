"""Minimal offline stub so SQLFluff's Jinja templater can parse dbt_utils calls without a DB connection."""


def generate_surrogate_key(field_list: list[str]) -> str:
    return "md5('surrogate_key')"


def deduplicate(relation: str, partition_by: str, order_by: str) -> str:
    return f"SELECT DISTINCT ON ({partition_by}) * FROM {relation} ORDER BY {partition_by}, {order_by}"
