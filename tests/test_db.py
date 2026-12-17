from pathlib import Path

import pytest

from dubai_property_analytics.db import conn_params, connect, load_transactions
from dubai_property_analytics.parsing import parse_transactions

FIXTURE = Path(__file__).parent / "fixtures" / "sample.csv"
SCHEMA = Path(__file__).parents[1] / "sql" / "schema.sql"


def test_conn_params_reads_env(monkeypatch) -> None:
    monkeypatch.setenv("POSTGRES_USER", "u")
    monkeypatch.setenv("POSTGRES_PASSWORD", "p")
    monkeypatch.setenv("POSTGRES_DB", "d")
    monkeypatch.delenv("POSTGRES_HOST", raising=False)

    params: dict[str, str] = conn_params()

    assert params["host"] == "localhost"
    assert params["dbname"] == "d"


@pytest.mark.integration
def test_select_one() -> None:
    with connect() as conn:
        assert conn.execute("SELECT 1").fetchone() == (1,)


@pytest.mark.integration
def test_load_transactions() -> None:
    with FIXTURE.open(encoding="utf-8-sig", newline="") as f:
        txs = parse_transactions(f)

    with connect() as conn:
        conn.execute(SCHEMA.read_text())
        assert load_transactions(conn, txs) == 7
        conn.rollback()
