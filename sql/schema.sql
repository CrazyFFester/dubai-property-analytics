CREATE TABLE IF NOT EXISTS transactions(
  transaction_number  TEXT      PRIMARY KEY,
  instance_date       TIMESTAMP NOT NULL,
  procedure           TEXT      NOT NULL,
  is_offplan          BOOLEAN   NOT NULL,
  is_freehold         BOOLEAN   NOT NULL,
  usage               TEXT,
  area_name           TEXT      NOT NULL,
  property_type       TEXT      NOT NULL,
  property_subtype    TEXT,
  value_aed           NUMERIC NOT NULL,
  actual_area_sqm     NUMERIC NOT NULL,
  rooms               TEXT,
  project             TEXT,
  master_project      TEXT
);

CREATE OR REPLACE VIEW sales AS SELECT
  instance_date,
  upper(area_name) AS area_name,
  property_type,
  property_subtype,
  is_offplan,
  rooms,
  actual_area_sqm,
  value_aed::float8 AS price,
  (value_aed / NULLIF(actual_area_sqm, 0))::float8 AS ppsqm,
  project,
  is_freehold
FROM transactions
WHERE procedure IN ('Sale', 'Sell - Pre registration', 'Delayed Sell');
