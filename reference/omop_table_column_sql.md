# Column definitions for an OMOP table

The body of the `CREATE TABLE` statement for one OMOP table: its
columns, in specification order, each with its duckdb type.

## Usage

``` r
omop_table_column_sql(table, con)
```

## Arguments

- table:

  OMOP table name

- con:

  A database connection, used to quote the column names

## Value

A length-one character vector, e.g.
`"\"person_id\" INTEGER, \"gender_concept_id\" INTEGER"`.

## Details

Only names and types are declared. The specification's `isRequired` and
`isPrimaryKey` are deliberately not turned into `NOT NULL` or
`PRIMARY KEY` constraints: these tables exist so that a query against
them succeeds, and constraints would only make them harder to write into
later.

## See also

Other OMOP-ES database registration:
[`duckdb_create_missing_omop_tables()`](https://rjbgoudie.github.io/omopesutils/reference/duckdb_create_missing_omop_tables.md),
[`duckdb_register_omop_es_datalake()`](https://rjbgoudie.github.io/omopesutils/reference/duckdb_register_omop_es_datalake.md),
[`duckdb_register_omop_es_output()`](https://rjbgoudie.github.io/omopesutils/reference/duckdb_register_omop_es_output.md),
[`duckdb_register_omop_es_single_batch()`](https://rjbgoudie.github.io/omopesutils/reference/duckdb_register_omop_es_single_batch.md),
[`duckdb_register_omop_vocabs()`](https://rjbgoudie.github.io/omopesutils/reference/duckdb_register_omop_vocabs.md),
[`duckdb_register_parquet_dir()`](https://rjbgoudie.github.io/omopesutils/reference/duckdb_register_parquet_dir.md),
[`omop_duckdb_type()`](https://rjbgoudie.github.io/omopesutils/reference/omop_duckdb_type.md),
[`omop_missing_tables()`](https://rjbgoudie.github.io/omopesutils/reference/omop_missing_tables.md)
