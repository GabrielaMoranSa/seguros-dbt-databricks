# How this project is tested

## Data tests
Data tests check the content of the tables after they are built. They include generic tests (unique, not_null, accepted_values, relationships), one package test (dbt_utils.unique_combination_of_columns), my own generic test no_negativo and one singular test.
For example, unique and not_null on poliza_id make sure that it is never duplicated and never empty.

## Source freshness
Freshness checks when the daily batches were loaded. It runs with dbt source freshness, not with dbt test.
For example, mov_polizas and mov_siniestros give a WARN after 27 hours and an ERROR after 31 hours without a new load.

## Unit tests
Unit tests check the logic of a model's SQL, with a small input that I write and the output I expect.
For example, in int_estado_poliza a policy that is created, cancelled and reinstated must end as active.

## Contracts
A contract is not a test: it fixes the column names, types and number of columns of a table when the table is built. If the SQL does not match, the table is not built.
For example, when I added marca_vehiculo to dim_poliza without declaring it, the buil failed with the message missing in contract.

## pytest
pytest checks the 3 scripts, not the SQL.
For example, the tests of generar_lotes.py make sure that the daily batches are generated correctly, and the test of validaciones.py make sure that the freMTPL2 files have the right columns and no empty values.