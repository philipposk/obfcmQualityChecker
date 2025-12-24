#' Pattern Detection Functions
#'
#' Functions for detecting suspicious patterns in data that may indicate
#' data fabrication or quality issues.
#'
#' @name pattern_detection
NULL

#' Check for round numbers
#'
#' Detects values ending in 0 or 5 which may indicate rounding or fabrication.
#'
#' @param data Data frame to check
#' @param columns Columns to check (default: all numeric)
#' @return Data frame with round number occurrences
#' @export
check_round_numbers <- function(data, columns = NULL) {
  cat("Checking for round numbers pattern...
")
  
  if (is.null(columns)) {
    columns <- names(data)[sapply(data, is.numeric)]
  }
  
  round_summary <- list()
  
  for (col in columns) {
    if (col %in% names(data) && is.numeric(data[[col]])) {
      values <- data[[col]][!is.na(data[[col]]) & data[[col]] != 0]
      
      if (length(values) > 100) {
        ends_in_0_or_5 <- sum(values %% 10 %in% c(0, 5), na.rm = TRUE)
        pct_round <- round(ends_in_0_or_5 / length(values) * 100, 2)
        
        multiples_of_10 <- sum(values %% 10 == 0, na.rm = TRUE)
        pct_mult10 <- round(multiples_of_10 / length(values) * 100, 2)
        
        multiples_of_5 <- sum(values %% 5 == 0, na.rm = TRUE)
        pct_mult5 <- round(multiples_of_5 / length(values) * 100, 2)
        
        round_summary[[col]] <- data.frame(
          column = col,
          total_values = length(values),
          ends_0_or_5 = ends_in_0_or_5,
          pct_ends_0_or_5 = pct_round,
          multiples_of_10 = multiples_of_10,
          pct_mult10 = pct_mult10,
          multiples_of_5 = multiples_of_5,
          pct_mult5 = pct_mult5,
          stringsAsFactors = FALSE
        )
      }
    }
  }
  
  if (length(round_summary) > 0) {
    return(bind_rows(round_summary))
  } else {
    return(data.frame())
  }
}

#' Check for repetitive sequences
#'
#' Detects repetitive patterns that may indicate systematic data issues.
#'
#' @param data Data frame to check
#' @param columns Columns to check
#' @return Data frame with repetitive sequences found
#' @export
check_repetitive_sequences <- function(data, columns = NULL) {
  cat("Checking for repetitive sequences...
")
  
  if (is.null(columns)) {
    columns <- names(data)[sapply(data, is.numeric)]
  }
  
  sequence_summary <- list()
  
  for (col in columns) {
    if (col %in% names(data) && is.numeric(data[[col]])) {
      values <- data[[col]][!is.na(data[[col]])]
      
      if (length(values) > 1000) {
        # Sample for large datasets
        if (length(values) > 10000) {
          values <- sample(values, 10000)
        }
        
        # Check for exact duplicates in sequence
        duplicates <- sum(duplicated(values))
        pct_duplicates <- round(duplicates / length(values) * 100, 2)
        
        # Check for patterns (e.g., same value repeated many times)
        value_counts <- table(values)
        max_repetition <- max(value_counts)
        pct_max_repetition <- round(max_repetition / length(values) * 100, 2)
        
        sequence_summary[[col]] <- data.frame(
          column = col,
          total_values = length(values),
          duplicate_count = duplicates,
          pct_duplicates = pct_duplicates,
          max_repetition = max_repetition,
          pct_max_repetition = pct_max_repetition,
          stringsAsFactors = FALSE
        )
      }
    }
  }
  
  if (length(sequence_summary) > 0) {
    return(bind_rows(sequence_summary))
  } else {
    return(data.frame())
  }
}

#' Check Benford's Law violations
#'
#' Statistical test for detecting anomalies using Benford's Law.
#'
#' @param data Data frame to check
#' @param columns Columns to check
#' @return Data frame with Benford's Law violations
#' @export
check_benford_law <- function(data, columns = NULL) {
  cat("Checking Benford's Law violations...
")
  
  if (is.null(columns)) {
    columns <- names(data)[sapply(data, is.numeric)]
  }
  
  benford_summary <- list()
  
  for (col in columns) {
    if (col %in% names(data) && is.numeric(data[[col]])) {
      values <- data[[col]][!is.na(data[[col]]) & data[[col]] > 0]
      
      if (length(values) > 1000) {
        # Get first digit
        first_digits <- as.numeric(substr(abs(values), 1, 1))
        first_digits <- first_digits[first_digits > 0 & first_digits < 10]
        
        if (length(first_digits) > 100) {
          # Expected Benford distribution
          benford_expected <- log10(1 + 1/1:9)
          
          # Observed distribution
          observed <- table(factor(first_digits, levels = 1:9))
          observed_pct <- as.numeric(observed) / sum(observed)
          
          # Chi-square test
          chi_sq <- sum((observed - sum(observed) * benford_expected)^2 / (sum(observed) * benford_expected))
          p_value <- 1 - pchisq(chi_sq, df = 8)
          
          # Maximum deviation
          max_deviation <- max(abs(observed_pct - benford_expected))
          
          benford_summary[[col]] <- data.frame(
            column = col,
            total_values = length(first_digits),
            chi_square = round(chi_sq, 2),
            p_value = round(p_value, 4),
            max_deviation = round(max_deviation, 4),
            violates_benford = p_value < 0.05,
            stringsAsFactors = FALSE
          )
        }
      }
    }
  }
  
  if (length(benford_summary) > 0) {
    return(bind_rows(benford_summary))
  } else {
    return(data.frame())
  }
}

#' Check manufacturer-specific patterns
#'
#' Identifies manufacturer-specific data quality issues.
#'
#' @param data Data frame to check
#' @param manufacturer_col Name of manufacturer column (default: "OEM")
#' @return Data frame with manufacturer-specific issues
#' @export
check_manufacturer_patterns <- function(data, manufacturer_col = "OEM") {
  cat("Checking manufacturer-specific patterns...
")
  
  if (!manufacturer_col %in% names(data)) {
    cat("Warning: Manufacturer column not found. Skipping manufacturer-specific checks.
")
    return(data.frame())
  }
  
  manufacturers <- unique(data[[manufacturer_col]])
  manufacturers <- manufacturers[!is.na(manufacturers)]
  
  pattern_summary <- list()
  
  for (mfr in manufacturers[1:min(10, length(manufacturers))]) {  # Limit to first 10 for performance
    mfr_data <- data[data[[manufacturer_col]] == mfr, ]
    
    if (nrow(mfr_data) > 100) {
      # Check numeric columns for patterns
      numeric_cols <- names(mfr_data)[sapply(mfr_data, is.numeric)]
      
      for (col in numeric_cols[1:min(5, length(numeric_cols))]) {  # Limit columns
        values <- mfr_data[[col]][!is.na(mfr_data[[col]])]
        
        if (length(values) > 50) {
          # Check for low variance (suspicious uniformity)
          cv <- sd(values, na.rm = TRUE) / mean(values, na.rm = TRUE)
          
          # Check for round numbers
          round_pct <- sum(values %% 10 == 0, na.rm = TRUE) / length(values) * 100
          
          pattern_summary[[paste(mfr, col, sep = "_")]] <- data.frame(
            manufacturer = mfr,
            column = col,
            n_vehicles = nrow(mfr_data),
            coefficient_of_variation = round(cv, 4),
            pct_round_numbers = round(round_pct, 2),
            suspicious = cv < 0.01 | round_pct > 80,
            stringsAsFactors = FALSE
          )
        }
      }
    }
  }
  
  if (length(pattern_summary) > 0) {
    return(bind_rows(pattern_summary))
  } else {
    return(data.frame())
  }
}

# ==============================================================================
# OVERREPRESENTATION ANALYSIS
# ==============================================================================
