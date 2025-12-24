#' Quality Check Functions
#'
#' Functions for performing basic quality checks on OBFCM data.
#'
#' @name quality_checks
NULL

#' Check for NA columns
#'
#' @param data Data frame to check
#' @param threshold Maximum allowed NA percentage (default: 50)
#' @return Data frame with columns exceeding threshold
#' @export
check_na_columns <- function(data) {
  cat("Checking for NA columns...
")
  na_summary <- data %>%
    summarise_all(~ sum(is.na(.))) %>%
    pivot_longer(everything(), names_to = "column", values_to = "na_count") %>%
    mutate(na_percentage = round(na_count / nrow(data) * 100, 2)) %>%
    arrange(desc(na_count))
  
  return(na_summary)
}

#' Check for zero columns
#'
#' @param data Data frame to check
#' @return Data frame with columns that are all zeros
#' @export
check_zero_columns <- function(data) {
  cat("Checking for zero columns...
")
  numeric_cols <- sapply(data, is.numeric)
  zero_summary <- data[, numeric_cols, drop = FALSE] %>%
    summarise_all(~ sum(. == 0, na.rm = TRUE)) %>%
    pivot_longer(everything(), names_to = "column", values_to = "zero_count") %>%
    mutate(zero_percentage = round(zero_count / nrow(data) * 100, 2)) %>%
    arrange(desc(zero_count))
  
  return(zero_summary)
}

#' Check for constant columns
#'
#' @param data Data frame to check
#' @return Data frame with constant columns
#' @export
check_constant_columns <- function(data) {
  cat("Checking for constant columns...
")
  constant_cols <- sapply(data, function(x) {
    if (is.numeric(x)) {
      x_clean <- x[!is.na(x)]
      if (length(x_clean) > 0) {
        return(length(unique(x_clean)) == 1)
      }
    } else {
      x_clean <- x[!is.na(x)]
      if (length(x_clean) > 0) {
        return(length(unique(x_clean)) == 1)
      }
    }
    return(FALSE)
  })
  
  constant_summary <- data.frame(
    column = names(constant_cols),
    is_constant = constant_cols,
    stringsAsFactors = FALSE
  ) %>%
    filter(is_constant == TRUE)
  
  return(constant_summary)
}

#' Check for low cardinality columns
#'
#' @param data Data frame to check
#' @param min_unique Minimum unique values required
#' @return Data frame with low cardinality columns
#' @export
check_low_cardinality <- function(data, min_expected_values = 5) {
  cat("Checking for low cardinality columns...
")
  
  # Known binary columns (should be excluded)
  known_binary <- c("Powertrain", "Fuel_type", "Is_PHEV")
  
  cardinality_summary <- sapply(data, function(x) {
    x_clean <- x[!is.na(x)]
    if (length(x_clean) > 0) {
      return(length(unique(x_clean)))
    }
    return(0)
  })
  
  low_cardinality <- data.frame(
    column = names(cardinality_summary),
    unique_values = cardinality_summary,
    stringsAsFactors = FALSE
  ) %>%
    filter(
      unique_values < min_expected_values,
      unique_values > 1,  # Exclude constants (handled separately)
      !column %in% known_binary  # Exclude known binary columns
    ) %>%
    arrange(unique_values)
  
  return(low_cardinality)
}

# ==============================================================================
# PATTERN DETECTION FUNCTIONS
# ==============================================================================

#' Check domain ranges
#'
#' @param data Data frame to check
#' @return Data frame with values outside domain ranges
#' @export
check_additional_domain <- function(data) {
  cat("Checking Additional Domain-Specific Issues...
")
  
  flags <- list()
  
  # Electric_range > 140 km
  if ("Electric_range" %in% names(data)) {
    flags$electric_range_high <- !is.na(data$Electric_range) & data$Electric_range > 140
  }
  
  # TA_CO2 > 101 g/km (likely non-PHEV)
  if ("TA_CO2" %in% names(data)) {
    flags$ta_co2_high <- !is.na(data$TA_CO2) & data$TA_CO2 > 101
  }
  
  return(flags)
}

# ==============================================================================
# BASIC DATA QUALITY CHECKS
# ==============================================================================

