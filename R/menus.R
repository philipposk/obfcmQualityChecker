#' Interactive Menu Functions
#'
#' Functions for interactive user selection of columns and patterns.
#'
#' @name menus
NULL

#' Get Column Selection from User
#'
#' Interactive menu for selecting which columns to check.
#'
#' @param available_columns Vector of available column names
#' @return Vector of selected column names
#' @export
get_column_selection <- function(data) {
  cat("
=== COLUMN SELECTION ===
")
  cat("1. Basic Package (columns used in Paper A analysis)
")
  cat("2. All columns in dataset
")
  cat("3. Specific columns (energy consumption, EDS, CO2)
")
  cat("4. Custom columns (enter column names)
")
  cat("5. Both general quality checks AND domain-specific validation
")
  
  choice <- readline("Enter your choice (1-5): ")
  
  columns <- NULL
  
  switch(choice,
    "1" = {
      available <- intersect(BASIC_PACKAGE_COLUMNS, names(data))
      missing <- setdiff(BASIC_PACKAGE_COLUMNS, names(data))
      
      if (length(missing) > 0) {
        cat("
Note: Some basic package columns not found in dataset:
")
        cat(paste(missing, collapse = ", "), "
")
        cat("This is normal if the dataset schema has changed.
")
      }
      
      columns <- available
      cat("
Selected", length(columns), "columns from Basic Package
")
    },
    "2" = {
      columns <- names(data)
      cat("
Selected all", length(columns), "columns
")
    },
    "3" = {
      energy_cols <- grep("energy|Energy|ENERGY|EC|RW_EC|TA_EC", names(data), value = TRUE)
      eds_cols <- grep("EDS|eds|electric.*share|Electric.*Share", names(data), value = TRUE)
      co2_cols <- grep("CO2|co2|CO_2|co_2", names(data), value = TRUE)
      columns <- unique(c(energy_cols, eds_cols, co2_cols))
      cat("
Selected", length(columns), "energy/EDS/CO2 related columns
")
    },
    "4" = {
      cat("
Enter column names (comma-separated):
")
      col_input <- readline("Columns: ")
      col_names <- strsplit(col_input, ",")[[1]]
      col_names <- trimws(col_names)
      columns <- intersect(col_names, names(data))
      
      if (length(columns) < length(col_names)) {
        missing <- setdiff(col_names, names(data))
        cat("
Warning: Some columns not found:", paste(missing, collapse = ", "), "
")
      }
      
      cat("
Selected", length(columns), "custom columns
")
    },
    "5" = {
      columns <- names(data)
      cat("
Selected all columns for comprehensive check
")
    }
  )
  
  return(columns)
}

#' Get Pattern Selection from User
#'
#' Interactive menu for selecting which pattern detection methods to use.
#'
#' @return List with pattern selections
#' @export
get_pattern_selection <- function() {
  cat("
=== PATTERN DETECTION OPTIONS ===
")
  cat("Select which pattern detection methods to use:
")
  cat("1. Round numbers (values ending in 0 or 5)
")
  cat("2. Repetitive sequences
")
  cat("3. Benford's Law violations
")
  cat("4. Manufacturer-specific patterns
")
  cat("5. All of the above
")
  cat("6. None (skip pattern detection)
")
  
  choice <- readline("Enter your choice (1-6): ")
  
  patterns <- list()
  
  switch(choice,
    "1" = { patterns$round_numbers = TRUE },
    "2" = { patterns$repetitive = TRUE },
    "3" = { patterns$benford = TRUE },
    "4" = { patterns$manufacturer = TRUE },
    "5" = {
      patterns$round_numbers = TRUE
      patterns$repetitive = TRUE
      patterns$benford = TRUE
      patterns$manufacturer = TRUE
    },
    "6" = { patterns$none = TRUE }
  )
  
  return(patterns)
}

# ==============================================================================
# MAIN EXECUTION
# ==============================================================================
