CREATE TABLE IF NOT EXISTS transactions(
  transaction_number  TEXT      PRIMARY KEY,
  instance_date       TIMESTAMP NOT NULL,
  procedure           TEXT      NOT NULL,
  is_offplan          BOOLEAN   NOT NULL,
  is_freehold         BOOLEAN   NOT NULL,
  usage               TEXT      NOT NULL,
  area_name           TEXT      NOT NULL,
  property_type       TEXT      NOT NULL,
  property_subtype    TEXT,
  value_aed           NUMERIC NOT NULL,
  actual_area_sqm     NUMERIC NOT NULL,
  rooms               TEXT,
  project             TEXT,
  master_project      TEXT
);
