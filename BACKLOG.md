# Backlog

Deferred until after MVP / EDA. Newest findings on top.

## Data / SQL
- [ ] **Split mixed DLD areas by project** (`Marsa Dubai` = Dubai Harbour + Bluewaters + JBR, `DMCC-EZ2` = Sobha Central): `area_aliases` maps whole areas only.
- [ ] **Include other DLD procedures** (developer registrations, lease-to-own): decide which count as market sales.

## Code / tests
- [ ] **`main(argv: list[str] | None = None)`** so the CLI can be called from a test.
- [ ] **Isolate integration tests from the dev database** (today: TRUNCATE inside a rolled-back transaction).

## CS50P final project (before July 2027)
- [ ] `project.py` (main + ≥ 3 top-level functions) and `test_project.py` in the repo root: decide how they fit the src layout.
- [ ] Rewrite README in my own words; add the CS50P video link.
