# Which OMOP tables are not already present

The tables in `tables` that are not in `existing`, compared ignoring
case.

## Usage

``` r
omop_missing_tables(tables, existing)
```

## Arguments

- tables:

  OMOP table names that should exist

- existing:

  Table and view names already in the schema

## Value

A character vector, a subset of `tables`.

## Details

Split out from
[`duckdb_create_missing_omop_tables()`](https://rjbgoudie.github.io/omopesutils/reference/duckdb_create_missing_omop_tables.md)
so that the choice of what to create can be checked without a database
connection. The names are returned as they are spelled in `tables`, not
as they appear in `existing`, since it is the specification's spelling
that the table should be created under.

## See also

Other OMOP-ES database registration:
[`duckdb_create_missing_omop_tables()`](https://rjbgoudie.github.io/omopesutils/reference/duckdb_create_missing_omop_tables.md),
[`duckdb_register_omop_es_datalake()`](https://rjbgoudie.github.io/omopesutils/reference/duckdb_register_omop_es_datalake.md),
[`duckdb_register_omop_es_output()`](https://rjbgoudie.github.io/omopesutils/reference/duckdb_register_omop_es_output.md),
[`duckdb_register_omop_es_single_batch()`](https://rjbgoudie.github.io/omopesutils/reference/duckdb_register_omop_es_single_batch.md),
[`duckdb_register_omop_vocabs()`](https://rjbgoudie.github.io/omopesutils/reference/duckdb_register_omop_vocabs.md),
[`duckdb_register_parquet_dir()`](https://rjbgoudie.github.io/omopesutils/reference/duckdb_register_parquet_dir.md),
[`omop_duckdb_type()`](https://rjbgoudie.github.io/omopesutils/reference/omop_duckdb_type.md),
[`omop_table_column_sql()`](https://rjbgoudie.github.io/omopesutils/reference/omop_table_column_sql.md)
