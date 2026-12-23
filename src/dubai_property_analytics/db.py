import os
from collections.abc import Iterable
from dataclasses import astuple, fields
from pathlib import Path

import psycopg

from dubai_property_analytics.parsing import Transaction

_PLACEHOLDERS: str = ", ".join(["%s"] * len(fields(Transaction)))
_COLUMNS: str = ", ".join(f.name for f in fields(Transaction))
INSERT_SQL = (
    f"INSERT INTO transactions ({_COLUMNS}) VALUES ({_PLACEHOLDERS}) "
    "ON CONFLICT (transaction_number) DO NOTHING"
)
SCHEMA_PATH = Path(__file__).parents[2] / "sql" / "schema.sql"


def conn_params() -> dict[str, str]:
    return {
        "host": os.environ.get("POSTGRES_HOST", "localhost"),
        "port": os.environ.get("POSTGRES_PORT", "5432"),
        "user": os.environ["POSTGRES_USER"],
        "password": os.environ["POSTGRES_PASSWORD"],
        "dbname": os.environ["POSTGRES_DB"],
    }


def connect() -> psycopg.Connection:
    return psycopg.connect(**conn_params())


def create_schema(conn: psycopg.Connection) -> None:
    conn.execute(SCHEMA_PATH.read_text())


def load_transactions(conn: psycopg.Connection, txs: Iterable[Transaction]) -> int:
    with conn.cursor() as cur:
        cur.executemany(INSERT_SQL, [astuple(t) for t in txs])
        return cur.rowcount
