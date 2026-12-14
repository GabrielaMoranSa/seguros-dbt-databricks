-- jobs/carga_raw.sql: la carga de cada mañana, la tarea «carga» del job carga_diaria.
-- Reconstruye las cuatro tablas de raw con todos los lotes que hay en el volumen.
-- Vive fuera de seguros/ para que dbt no la lea. El job la lee de main, así que llega a main por un PR.

CREATE OR REPLACE TABLE workspace.raw.mov_polizas AS
SELECT *, current_timestamp() AS _loaded_at
FROM read_files('/Volumes/workspace/raw/landing/mov_polizas_*.csv', format => 'csv', header => true);

CREATE OR REPLACE TABLE workspace.raw.mov_siniestros AS
SELECT *, current_timestamp() AS _loaded_at
FROM read_files('/Volumes/workspace/raw/landing/mov_siniestros_*.csv', format => 'csv', header => true);

CREATE OR REPLACE TABLE workspace.raw.recibos AS
SELECT *, current_timestamp() AS _loaded_at
FROM read_files('/Volumes/workspace/raw/landing/recibos_*.csv', format => 'csv', header => true);

CREATE OR REPLACE TABLE workspace.raw.cobros AS
SELECT *, current_timestamp() AS _loaded_at
FROM read_files('/Volumes/workspace/raw/landing/cobros_*.csv', format => 'csv', header => true);
