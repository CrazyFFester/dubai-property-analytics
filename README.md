# Dubai Property Analytics

[![CI](https://github.com/CrazyFFester/dubai-property-analytics/actions/workflows/ci.yml/badge.svg)](https://github.com/CrazyFFester/dubai-property-analytics/actions/workflows/ci.yml)

ETL pipeline that ingests Dubai Land Department (DLD) transaction exports into PostgreSQL
with validation and deduplication, plus SQL analytics on Dubai property prices.

**Stage 1 (MVP):** DLD CSV → typed, validated `Transaction` records → PostgreSQL → SQL analytics.
One month of sales (October 2026, 12,015 transactions) loads in about a second.

## Stack
Python 3.13 · uv · PostgreSQL 17 (Docker Compose) · psycopg 3 · pytest · Ruff

## How it works
```
data/raw/*.csv  (DLD export: UTF-8 BOM, multiline quoted fields)
  └─ parse_transactions   header check → typed Transaction per row
                          (Decimal money, booleans, NA/empty → None),
                          dedup by transaction number, bad rows logged and skipped
       └─ load_transactions   executemany INSERT … ON CONFLICT DO NOTHING (idempotent)
            └─ PostgreSQL `transactions`
                 └─ sql/queries/*.sql   analytics
```

## Results (October 2026)
Sales only (`Sale`, `Sell - Pre registration`, `Delayed Sell`), medians to resist outliers.

### Top-10 areas by median price per sqm
[`sql/queries/01_top_areas_price_per_sqm.sql`](sql/queries/01_top_areas_price_per_sqm.sql), areas with ≥ 30 deals.

| Area (DLD name) | Known as | Deals | Median AED / sqm |
|---|---|---:|---:|
| Tecom Site A | | 35 | 41,123 |
| Palm Jumeirah | Palm Jumeirah | 98 | 37,389 |
| Business Park | | 130 | 37,220 |
| Dubai Maritime City | Dubai Maritime City | 117 | 34,549 |
| Saih Shuaib 1 | | 36 | 33,254 |
| Al Wasl | Al Wasl | 41 | 33,028 |
| Madinat Dubai Almelaheyah | Mina Rashid | 107 | 31,592 |
| Dmcc-Ez2 | JLT / Uptown Dubai | 101 | 31,108 |
| Palm Jabal Ali | Palm Jebel Ali | 44 | 31,092 |
| Burj Khalifa | Downtown Dubai | 167 | 29,476 |

![Top-10 areas by median AED per sqm](docs/images/top_areas_price_per_sqm.png)

Waterfront and master-planned areas lead. DLD uses official area names
(e.g. Dubai Marina is `Marsa Dubai`, Downtown is `BURJ KHALIFA`).

### Off-plan vs ready
[`sql/queries/02_offplan_vs_ready.sql`](sql/queries/02_offplan_vs_ready.sql), groups with ≥ 30 deals.

| Property type | Off-plan | Deals | Median price, AED | Median AED / sqm |
|---|:---:|---:|---:|---:|
| Building | no | 297 | 3,500,000 | 17,249 |
| Building | yes | 555 | 4,010,419 | 22,193 |
| Land | no | 1,426 | 4,214,714 | 10,167 |
| Unit | no | 3,153 | 1,200,000 | 15,345 |
| Unit | yes | 6,060 | 1,197,306 | 19,431 |

Off-plan apartments sell at the same median ticket as ready ones (~1.2M AED) but cost
**~27% more per sqm**: buyers trade space for a new building and a payment plan.
Off-plan makes up two thirds of apartment sales.

## Setup
```sh
cp .env.example .env                           # set POSTGRES_PASSWORD
docker compose up -d
uv sync
```

## Usage
Download the transactions CSV from [DLD Open Data](https://dubailand.gov.ae/en/open-data/real-estate-data/)
into `data/raw/` (gitignored), then:
```sh
uv run --env-file .env dubai-property-analytics data/raw/transactions_2026_10.csv
# INFO dubai_property_analytics.parsing: parsed 12015, skipped 0, duplicates 2, conflicts 0
# INFO dubai_property_analytics: loaded 12015

docker compose exec -T db psql -U dpa -d dubai_property < sql/queries/01_top_areas_price_per_sqm.sql
```
Re-running the load is safe: already loaded transactions are skipped (`loaded 0`).

## Data conventions
- money as `Decimal` in AED, areas in square meters (`_sqm` suffix)
- empty, whitespace-only or `NA` optional fields become `None`
- invalid values raise `ValueError`; the row is logged and skipped
- duplicate transaction numbers: identical rows are dropped, conflicting ones keep the first and log a warning

## Limitations
- One month of data (October 2026); no trends yet.
- Only three sale procedures; developer registrations and lease-to-own are excluded.
- Query 01 mixes apartments, villas and land in one median per area.
- The top area, Tecom Site A, rests on only 35 deals (cutoff is 30), so its median is noisy.
- DLD spells some area names in mixed case (BUSINESS BAY / Business Bay); query 01 merges them with `initcap`.
- Area names are DLD's official names, not the marketing names buyers use.

## Layout
```
src/dubai_property_analytics/
  __init__.py  CLI: CSV → parse → create schema → load
  parsing.py   Transaction dataclass, header check, row parsing, dedup
  db.py        connection from env, create_schema, load_transactions
sql/
  schema.sql   transactions table
  queries/     analytics queries
tests/         unit tests + integration tests against Postgres
data/raw/      raw DLD exports (gitignored)
```

## Development
```sh
uv run ruff check --fix && uv run ruff format  # lint + format
uv run pytest -q                               # unit tests
uv run --env-file .env pytest -m integration   # needs running Postgres
```

## Roadmap
- [x] Project skeleton (uv, src layout, Ruff, pytest)
- [x] DLD Open Data → PostgreSQL ingestion + tests
  - [x] Row parsing into a typed `Transaction` (decimals, booleans, optional fields)
  - [x] Bulk CSV parsing with header check, dedup and bad-row logging
  - [x] Schema + idempotent loading into PostgreSQL
  - [x] SQL analytics: price per sqm by area, off-plan vs ready
- [ ] EDA
- [ ] Price modeling (baseline regression)
- [ ] API
- [ ] LLM assistant (text-to-SQL over the transactions data)
