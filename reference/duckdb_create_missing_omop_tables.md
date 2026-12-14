# Create empty tables for any missing OMOP tables

Creates an empty table, with the columns and types given by
[`omop_metadata_field_level()`](https://rjbgoudie.github.io/omopesutils/reference/omop_metadata_field_level.md),
for every OMOP CDM table that is not already present in `schema`.

## Usage

``` r
duckdb_create_missing_omop_tables(
  con,
  schema = "dbo",
  tables = omop_all_tables()
)
```

## Arguments

- con:

  A database connection

- schema:

  Name of the schema to create the tables in. If `NULL`, they are
  created in the connection's default schema.

- tables:

  OMOP table names to ensure exist. Defaults to every table in the CDM;
  pass
  [`omop_cdm_tables()`](https://rjbgoudie.github.io/omopesutils/reference/omop_cdm_tables.md)
  for just the clinical data tables.

## Value

The names of the tables that were created, invisibly.

## Details

Some OMOP tools expect every table in the CDM to exist, and fail on a
database that is missing the ones an extract happened not to produce.
This creates those tables so that a query against them returns no rows
rather than an error.

Tables that already exist are left completely alone, whether they are
tables or views, so this can be run after registering an extract without
displacing anything that was registered. Names are compared ignoring
case.

Unlike the rest of the registration functions, which create views over
files on disk, these are real (if empty) tables — there is no file for
them to be a view over. They hold no rows, so nothing is copied.

Note that this will happily create an empty `concept` table if the
vocabulary tables have not been registered, which is unlikely to be what
you want: register the vocabulary first, with
[`duckdb_register_omop_es_output()`](https://rjbgoudie.github.io/omopesutils/reference/duckdb_register_omop_es_output.md)
or
[`duckdb_register_omop_vocabs()`](https://rjbgoudie.github.io/omopesutils/reference/duckdb_register_omop_vocabs.md).

## See also

[`duckdb_register_omop_es_output()`](https://rjbgoudie.github.io/omopesutils/reference/duckdb_register_omop_es_output.md),
which can do this as part of registering an extract.

Other OMOP-ES database registration:
[`duckdb_register_omop_es_datalake()`](https://rjbgoudie.github.io/omopesutils/reference/duckdb_register_omop_es_datalake.md),
[`duckdb_register_omop_es_output()`](https://rjbgoudie.github.io/omopesutils/reference/duckdb_register_omop_es_output.md),
[`duckdb_register_omop_es_single_batch()`](https://rjbgoudie.github.io/omopesutils/reference/duckdb_register_omop_es_single_batch.md),
[`duckdb_register_omop_vocabs()`](https://rjbgoudie.github.io/omopesutils/reference/duckdb_register_omop_vocabs.md),
[`duckdb_register_parquet_dir()`](https://rjbgoudie.github.io/omopesutils/reference/duckdb_register_parquet_dir.md),
[`omop_duckdb_type()`](https://rjbgoudie.github.io/omopesutils/reference/omop_duckdb_type.md),
[`omop_missing_tables()`](https://rjbgoudie.github.io/omopesutils/reference/omop_missing_tables.md),
[`omop_table_column_sql()`](https://rjbgoudie.github.io/omopesutils/reference/omop_table_column_sql.md)

## Examples

``` r
if (FALSE) { # \dontrun{
db <- DBI::dbConnect(duckdb::duckdb())
duckdb_register_omop_es_output(db, extract_path, omop_es_path)
duckdb_create_missing_omop_tables(db, schema = "dbo")
} # }
```
