import os
from collections.abc import Iterable
from dataclasses import astuple, fields

import psycopg

from dubai_property_analytics.parsing import Transaction

_PLACEHOLDERS: str = ", ".join(["%s"] * len(fields(Transaction)))
INSERT_SQL = (
    f"INSERT INTO transactions VALUES ({_PLACEHOLDERS}) ON CONFLICT (transaction_number) DO NOTHING"
)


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


def load_transactions(conn: psycopg.Connection, txs: Iterable[Transaction]) -> int:
    with conn.cursor() as cur:
        cur.executemany(INSERT_SQL, [astuple(t) for t in txs])
        return cur.rowcount
