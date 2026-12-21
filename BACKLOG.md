# Backlog

Deferred until after MVP / EDA. Newest findings on top.

## Data / SQL
- [ ] **Normalize `area_name` case at load time.** DLD writes some areas in mixed case (`BUSINESS BAY` / `Business Bay`; 101 names, ~4.8k rows). Query 01 merges them with `initcap` (e71c399); normalize once in `parse_row` instead, then reload.
- [ ] **Map DLD area names to marketing names** (`Marsa Dubai` → Dubai Marina, `Burj Khalifa` → Downtown Dubai, `DMCC-EZ2` → JLT / Uptown). Small mapping table joined in queries and charts.
- [ ] **Split query 01 medians by `property_type`**: units, buildings and land are mixed in one median per area.
- [ ] **Include other DLD procedures** (developer registrations, lease-to-own): decide which count as market sales.
- [ ] **Make `usage` optional**: newer DLD exports have `USAGE_EN` empty in every row. `usage: str | None` via `_none_if_empty`, drop `NOT NULL` in `sql/schema.sql`.

## Code / tests
- [ ] **`main(argv: list[str] | None = None)`** so the CLI can be called from a test.
- [ ] **Isolate integration tests from the dev database** (today: TRUNCATE inside a rolled-back transaction).

## CS50P final project (before July 2027)
- [ ] `project.py` (main + ≥ 3 top-level functions) and `test_project.py` in the repo root: decide how they fit the src layout.
- [ ] Rewrite README in my own words; add the CS50P video link.
