#' Map an OMOP CDM datatype to a duckdb column type
#'
#' Translates the `cdmDatatype` column of [omop_metadata_field_level()] into
#' the type to declare when creating a column in duckdb.
#'
#' @details
#' The specification uses only a handful of types. `integer` becomes
#' `INTEGER`, `float` becomes `DOUBLE`, `date` becomes `DATE`, `datetime`
#' becomes `TIMESTAMP`, and every `varchar(...)` becomes `VARCHAR` --- duckdb
#' does not enforce a declared length, so `varchar(50)` and `varchar(MAX)` are
#' the same type to it.
#'
#' Matching ignores case, because the shipped v5.4 specification spells one
#' field's type `Integer` rather than `integer`.
#'
#' An unrecognised type is an error rather than a guess, so that a future
#' revision of the specification is noticed here rather than producing a table
#' whose columns are silently the wrong type.
#'
#' @param cdm_datatype A character vector of `cdmDatatype` values.
#' @returns A character vector of duckdb type names, the same length as
#'   `cdm_datatype`.
#' @family OMOP-ES database registration
#' @keywords internal
#' @importFrom cli cli_abort
#' @importFrom dplyr case_when
#' @importFrom stringr str_detect str_to_lower
omop_duckdb_type <- function(cdm_datatype) {
  normalised <- stringr::str_to_lower(trimws(cdm_datatype))

  duckdb_type <- dplyr::case_when(
    normalised == "integer" ~ "INTEGER",
    normalised == "float" ~ "DOUBLE",
    normalised == "date" ~ "DATE",
    normalised == "datetime" ~ "TIMESTAMP",
    stringr::str_detect(normalised, "^varchar") ~ "VARCHAR",
    TRUE ~ NA_character_
  )

  if (anyNA(duckdb_type)) {
    unknown <- unique(cdm_datatype[is.na(duckdb_type)])
    cli::cli_abort(c(
      "Cannot translate {length(unknown)} OMOP datatype{?s} into a duckdb
       type: {.val {unknown}}.",
      i = "Add {cli::qty(length(unknown))}{?it/them} to
           {.fun omop_duckdb_type}."
    ))
  }

  duckdb_type
}

#' Column definitions for an OMOP table
#'
#' The body of the `CREATE TABLE` statement for one OMOP table: its columns,
#' in specification order, each with its duckdb type.
#'
#' @details
#' Only names and types are declared. The specification's `isRequired` and
#' `isPrimaryKey` are deliberately not turned into `NOT NULL` or `PRIMARY KEY`
#' constraints: these tables exist so that a query against them succeeds, and
#' constraints would only make them harder to write into later.
#'
#' @param table OMOP table name
#' @param con A database connection, used to quote the column names
#' @returns A length-one character vector, e.g.
#'   `"\"person_id\" INTEGER, \"gender_concept_id\" INTEGER"`.
#' @family OMOP-ES database registration
#' @keywords internal
#' @importFrom DBI dbQuoteIdentifier
#' @importFrom cli cli_abort
omop_table_column_sql <- function(table, con) {
  fields <- omop_metadata_field_level() |>
    dplyr::filter(cdmTableName == table)

  if (nrow(fields) == 0L) {
    cli::cli_abort(c(
      "{.val {table}} is not a table in the OMOP CDM specification.",
      i = "See {.fun omop_all_tables} for the tables that are."
    ))
  }

  paste(
    DBI::dbQuoteIdentifier(con, fields$cdmFieldName),
    omop_duckdb_type(fields$cdmDatatype),
    collapse = ", "
  )
}

#' Which OMOP tables are not already present
#'
#' The tables in `tables` that are not in `existing`, compared ignoring case.
#'
#' @details
#' Split out from [duckdb_create_missing_omop_tables()] so that the choice of
#' what to create can be checked without a database connection. The names are
#' returned as they are spelled in `tables`, not as they appear in `existing`,
#' since it is the specification's spelling that the table should be created
#' under.
#'
#' @param tables OMOP table names that should exist
#' @param existing Table and view names already in the schema
#' @returns A character vector, a subset of `tables`.
#' @family OMOP-ES database registration
#' @keywords internal
#' @importFrom stringr str_to_lower
omop_missing_tables <- function(tables, existing) {
  tables[!stringr::str_to_lower(tables) %in% stringr::str_to_lower(existing)]
}

#' Create empty tables for any missing OMOP tables
#'
#' Creates an empty table, with the columns and types given by
#' [omop_metadata_field_level()], for every OMOP CDM table that is not already
#' present in `schema`.
#'
#' @details
#' Some OMOP tools expect every table in the CDM to exist, and fail on a
#' database that is missing the ones an extract happened not to produce. This
#' creates those tables so that a query against them returns no rows rather
#' than an error.
#'
#' Tables that already exist are left completely alone, whether they are
#' tables or views, so this can be run after registering an extract without
#' displacing anything that was registered. Names are compared ignoring case.
#'
#' Unlike the rest of the registration functions, which create views over
#' files on disk, these are real (if empty) tables --- there is no file for
#' them to be a view over. They hold no rows, so nothing is copied.
#'
#' Note that this will happily create an empty `concept` table if the
#' vocabulary tables have not been registered, which is unlikely to be what
#' you want: register the vocabulary first, with
#' [duckdb_register_omop_es_output()] or [duckdb_register_omop_vocabs()].
#'
#' @param con A database connection
#' @param schema Name of the schema to create the tables in. If `NULL`, they
#'   are created in the connection's default schema.
#' @param tables OMOP table names to ensure exist. Defaults to every table in
#'   the CDM; pass [omop_cdm_tables()] for just the clinical data tables.
#' @returns The names of the tables that were created, invisibly.
#' @family OMOP-ES database registration
#' @seealso [duckdb_register_omop_es_output()], which can do this as part of
#'   registering an extract.
#' @examples
#' \dontrun{
#' db <- DBI::dbConnect(duckdb::duckdb())
#' duckdb_register_omop_es_output(db, extract_path, omop_es_path)
#' duckdb_create_missing_omop_tables(db, schema = "dbo")
#' }
#' @importFrom DBI dbExecute dbListTables
#' @importFrom cli cli_progress_done cli_progress_step
#' @importFrom glue glue
#' @importFrom stringr str_to_lower
#' @export
duckdb_create_missing_omop_tables <- function(
  con,
  schema = "dbo",
  tables = omop_all_tables()
) {
  if (!is.null(schema)) {
    existing <- dbListTablesAndViewsInSchema(con, schema)
    schema_string <- glue::glue("{schema}.")
    where <- glue::glue("schema '{schema}'")
  } else {
    existing <- DBI::dbListTables(con)
    schema_string <- ""
    where <- "the default schema"
  }

  missing <- omop_missing_tables(tables, existing)

  prog <- cli::cli_progress_step(
    "Creating {length(missing)} missing OMOP table{?s} in {where}"
  )

  for (table in missing) {
    columns <- omop_table_column_sql(table, con)
    DBI::dbExecute(
      con,
      glue::glue("CREATE TABLE {schema_string}{table} ({columns});")
    )
  }

  cli::cli_progress_done(prog)

  invisible(missing)
}
