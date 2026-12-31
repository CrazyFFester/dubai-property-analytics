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
  value_aed           NUMERIC   NOT NULL,
  actual_area_sqm     NUMERIC   NOT NULL,
  rooms               TEXT,
  project             TEXT,
  master_project      TEXT
);

CREATE TABLE IF NOT EXISTS area_aliases(
  area_name       TEXT  PRIMARY KEY,
  marketing_name  TEXT  NOT NULL
);

INSERT INTO area_aliases (area_name, marketing_name)
VALUES
  ('BURJ KHALIFA',                      'Downtown Dubai'),
  ('HADAEQ SHEIKH MOHAMMED BIN RASHID', 'Dubai Hills'),
  ('AL KHAIRAN FIRST',                  'Dubai Creek Harbour'),
  ('MADINAT AL MATAAR',                 'Dubai South'),
  ('MADINAT HIND 4',                    'Damac Hills 2'),
  ('AL YELAYISS 1',                     'Damac Islands'),
  ('AL HEBIAH FIFTH',                   'Damac Lagoons')
ON CONFLICT (area_name) DO UPDATE
  SET marketing_name = EXCLUDED.marketing_name;

CREATE OR REPLACE VIEW sales AS SELECT
  instance_date,
  upper(t.area_name) AS area_name,
  property_type,
  property_subtype,
  is_offplan,
  rooms,
  actual_area_sqm,
  value_aed::float8 AS price,
  (value_aed / NULLIF(actual_area_sqm, 0))::float8 AS ppsqm,
  project,
  is_freehold,
  COALESCE(a.marketing_name, initcap(t.area_name)) AS area_label
FROM transactions AS t
LEFT JOIN area_aliases AS a ON a.area_name = upper(t.area_name)
WHERE procedure IN ('Sale', 'Sell - Pre registration', 'Delayed Sell');
