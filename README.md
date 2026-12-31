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
                 └─ `sales` view sale procedures only, normalized areas, price per sqm
                      └─ sql/queries/*.sql   analytics
```

## Results (October 2026)
Sales only (`Sale`, `Sell - Pre registration`, `Delayed Sell`), medians to resist outliers.

### Top-10 areas by median flat price per sqm
[`sql/queries/01_top_areas_price_per_sqm.sql`](sql/queries/01_top_areas_price_per_sqm.sql), flats only, areas with ≥ 30 deals.

| Area (DLD name) | Known as | Deals | Median AED / sqm |
|---|---|---:|---:|
| Business Park | | 127 | 37,129 |
| Palm Jumeirah | Palm Jumeirah | 85 | 35,730 |
| Dubai Maritime City | Dubai Maritime City | 114 | 34,487 |
| Al Wasl | Al Wasl | 36 | 33,311 |
| Madinat Dubai Almelaheyah | Mina Rashid | 107 | 31,592 |
| DMCC-EZ2 | Sobha Central | 100 | 31,135 |
| Al Thanyah Fifth | JLT / Jumeirah Islands | 35 | 29,024 |
| Burj Khalifa | Downtown Dubai | 144 | 28,642 |
| Bukadra | Sobha Hartland 2 | 51 | 27,986 |
| Al Khairan First | Dubai Creek Harbour | 133 | 27,248 |

![Top-10 areas by median AED per sqm](docs/images/top_areas_price_per_sqm.png)

Waterfront and master-planned areas lead. DLD uses official area names
(e.g. Downtown is `BURJ KHALIFA`).

### Off-plan vs ready
[`sql/queries/02_offplan_vs_ready.sql`](sql/queries/02_offplan_vs_ready.sql), groups with ≥ 30 deals. Each cell is ready / off-plan.

| Subtype | Deals | Median price, AED | Median sqm | Median AED / sqm | Δ AED / sqm |
|---|---:|---:|---:|---:|---:|
| Flat | 2,866 / 5,605 | 1,180,000 / 1,156,200 | 81 / 67 | 14,925 / 19,039 | +28% |
| Office | 132 / 287 | 2,237,500 / 1,981,512 | 111 / 84 | 21,665 / 24,021 | +11% |
| Villa | 297 / 555 | 3,500,000 / 4,010,419 | 197 / 182 | 17,249 / 22,193 | +29% |

Flats by rooms: [`sql/queries/03_offplan_flats_by_rooms.sql`](sql/queries/03_offplan_flats_by_rooms.sql).

| Rooms | Deals | Median price, AED | Median sqm | Median AED / sqm | Δ AED / sqm |
|---|---:|---:|---:|---:|---:|
| Studio | 588 / 1,966 | 554,849 / 701,504 | 41 / 36 | 14,379 / 19,224 | +34% |
| 1 B/R | 1,242 / 2,295 | 1,034,188 / 1,216,320 | 75 / 69 | 14,332 / 17,942 | +25% |
| 2 B/R | 778 / 1,107 | 1,850,000 / 2,262,439 | 119 / 112 | 15,703 / 20,774 | +32% |
| 3 B/R | 218 / 212 | 3,775,000 / 3,644,312 | 176 / 169 | 20,381 / 19,564 | −4% |

Off-plan flats cost **28% more per sqm** than ready ones. The median ticket is almost the same
(1,156,200 vs 1,180,000 AED, −2%) because the mix differs: studios are 35% of off-plan flat sales
but only 21% of ready ones, and they pull the off-plan median down. With the same number of rooms,
off-plan is more expensive both per flat and per sqm, except for 3 B/R.

The premium also holds within areas: off-plan flats cost more per sqm in 13 of the 14 areas
with ≥ 30 deals on each side (median ratio ~1.34; the exception is Meydan One), so location alone
does not explain it. Query: [`04_offplan_premium_by_area.sql`](sql/queries/04_offplan_premium_by_area.sql).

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
- empty or whitespace-only optional fields become `None`; for `rooms`, `NA` does too
- invalid values raise `ValueError`; the row is logged and skipped
- duplicate transaction numbers: identical rows are dropped, conflicting ones keep the first and log a warning

## Limitations
- One month of data (October 2026); no trends yet.
- Only three sale procedures; developer registrations and lease-to-own are excluded.
- Some top-10 medians rest on few deals (Al Thanyah Fifth 35, Al Wasl 36; cutoff is 30), so they are noisy.
- DLD spells some area names in mixed case (BUSINESS BAY / Business Bay); the `sales` view merges them with `upper`.
- `area_label` in the `sales` view gives marketing names for 7 areas; the queries above still group by DLD names.

## Layout
```
src/dubai_property_analytics/
  __init__.py  CLI: CSV → parse → create schema → load
  parsing.py   Transaction dataclass, header check, row parsing, dedup
  db.py        connection from env, create_schema, load_transactions
sql/
  schema.sql   transactions and area_aliases tables, sales view
  queries/     analytics queries
notebooks/     EDA and price baseline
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
- [x] EDA
- [x] Price baseline: linear regression, 9.5% median error vs 44.5% for a constant median ([notebook](notebooks/02_baseline.ipynb))
- [ ] Price model on several months, split by time
- [ ] API
- [ ] LLM assistant (text-to-SQL over the transactions data)
