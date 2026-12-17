"""Minimal offline stub so SQLFluff's Jinja templater can parse dbt_utils calls without a DB connection."""


def generate_surrogate_key(field_list: list[str]) -> str:
    return "md5('surrogate_key')"
