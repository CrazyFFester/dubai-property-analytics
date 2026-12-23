import logging
import sys
from pathlib import Path

from dubai_property_analytics.db import connect, create_schema, load_transactions
from dubai_property_analytics.parsing import parse_transactions

logger = logging.getLogger(__name__)


def main() -> None:
    logging.basicConfig(level=logging.INFO, format="%(levelname)s %(name)s: %(message)s")
    path = Path(sys.argv[1])

    with path.open(encoding="utf-8-sig", newline="") as f:
        txs = parse_transactions(f)

    if not txs:
        sys.exit(f"no valid transactions in {path}")

    with connect() as conn:
        create_schema(conn)
        n: int = load_transactions(conn, txs)

    logger.info("loaded %d", n)
