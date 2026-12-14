# Map an OMOP CDM datatype to a duckdb column type

Translates the `cdmDatatype` column of
[`omop_metadata_field_level()`](https://rjbgoudie.github.io/omopesutils/reference/omop_metadata_field_level.md)
into the type to declare when creating a column in duckdb.

## Usage

``` r
omop_duckdb_type(cdm_datatype)
```

## Arguments

- cdm_datatype:

  A character vector of `cdmDatatype` values.

## Value

A character vector of duckdb type names, the same length as
`cdm_datatype`.

## Details

The specification uses only a handful of types. `integer` becomes
`INTEGER`, `float` becomes `DOUBLE`, `date` becomes `DATE`, `datetime`
becomes `TIMESTAMP`, and every `varchar(...)` becomes `VARCHAR` — duckdb
does not enforce a declared length, so `varchar(50)` and `varchar(MAX)`
are the same type to it.

Matching ignores case, because the shipped v5.4 specification spells one
field's type `Integer` rather than `integer`.

An unrecognised type is an error rather than a guess, so that a future
revision of the specification is noticed here rather than producing a
table whose columns are silently the wrong type.

## See also

Other OMOP-ES database registration:
[`duckdb_create_missing_omop_tables()`](https://rjbgoudie.github.io/omopesutils/reference/duckdb_create_missing_omop_tables.md),
[`duckdb_register_omop_es_datalake()`](https://rjbgoudie.github.io/omopesutils/reference/duckdb_register_omop_es_datalake.md),
[`duckdb_register_omop_es_output()`](https://rjbgoudie.github.io/omopesutils/reference/duckdb_register_omop_es_output.md),
[`duckdb_register_omop_es_single_batch()`](https://rjbgoudie.github.io/omopesutils/reference/duckdb_register_omop_es_single_batch.md),
[`duckdb_register_omop_vocabs()`](https://rjbgoudie.github.io/omopesutils/reference/duckdb_register_omop_vocabs.md),
[`duckdb_register_parquet_dir()`](https://rjbgoudie.github.io/omopesutils/reference/duckdb_register_parquet_dir.md),
[`omop_missing_tables()`](https://rjbgoudie.github.io/omopesutils/reference/omop_missing_tables.md),
[`omop_table_column_sql()`](https://rjbgoudie.github.io/omopesutils/reference/omop_table_column_sql.md)
