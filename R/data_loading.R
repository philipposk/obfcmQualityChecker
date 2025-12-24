#' Data Loading and File Handling Functions
#'
#' Functions for loading OBFCM data from various formats including
#' compressed files (ZIP, 7Z).
#'
#' @name data_loading
NULL

#' Check if file is compressed
#'
#' @param filepath Path to file
#' @return Logical indicating if file is compressed
#' @export
is_compressed <- function(filepath) {
  ext <- tolower(tools::file_ext(filepath))
  return(ext %in% c("zip", "7z", "gz", "bz2"))
}

#' Extract compressed file
#'
#' @param filepath Path to compressed file
#' @param output_dir Directory to extract to
#' @return Path to extracted file
#' @export
extract_file <- function(filepath, output_dir = tempdir()) {
  # Implementation from original script
  # This is a placeholder - actual implementation should be copied from original
  stop("Function needs to be copied from original OBFCM_Data_Quality_Checker.R")
}

#' Load OBFCM data
#'
#' Efficiently loads OBFCM data using data.table for large datasets.
#'
#' @param filepath Path to data file (CSV, ZIP, 7Z)
#' @param nrows Optional limit on number of rows to read
#' @return Data frame or data.table
#' @export
load_data <- function(filepath, nrows = NULL) {
  cat("Loading data from:", filepath, "
")
  
  if (is_compressed(filepath)) {
    cat("Detected compressed file. Extracting...
")
    extracted_file <- extract_file(filepath)
    if (is.null(extracted_file)) {
      stop("Could not extract compressed file. Please extract manually.")
    }
    filepath <- extracted_file
    cat("Extracted to:", filepath, "
")
  }
  
  cat("Reading data (this may take a few minutes for large files)...
")
  
  tryCatch({
    if (!is.null(nrows)) {
      data <- fread(filepath, nrows = nrows, showProgress = TRUE)
    } else {
      data <- fread(filepath, showProgress = TRUE)
    }
    cat("Successfully loaded", nrow(data), "rows and", ncol(data), "columns
")
    return(data)
  }, error = function(e) {
    cat("data.table failed, trying readr...
")
    if (!is.null(nrows)) {
      data <- read_csv(filepath, n_max = nrows, show_col_types = FALSE, progress = TRUE)
    } else {
      data <- read_csv(filepath, show_col_types = FALSE, progress = TRUE)
    }
    cat("Successfully loaded", nrow(data), "rows and", ncol(data), "columns
")
    return(data)
  })
}


# ==============================================================================
# COLUMN NAME MAPPING
# ==============================================================================

# Map raw OBFCM column names to standard names

#' Map column names to standard format
#'
#' Maps raw OBFCM column names to standardized names used in analysis.
#'
#' @param data Data frame with raw column names
#' @return Data frame with standardized column names
#' @export
map_column_names <- function(data) {
  cat("Mapping column names to standard format...
")
  
  # Column mapping dictionary
  mappings <- list(
    # Mileage columns
    "Mileage_Tot" = c("OBFCM_TotLifetimeDist_km", "Mileage_Tot", "distance_total"),
    "Mileage_CD_Eng_Off" = c("OBFCM_ChargeDeplOprEngineOff_km", "Mileage_CD_Eng_Off", "distance_CD"),
    "Mileage_CD_Eng_On" = c("OBFCM_ChargeDeplOprEngineOn_km", "Mileage_CD_Eng_On"),
    "Mileage_CI" = c("OBFCM_ChargeIncrOpr_km", "Mileage_CI"),
    "Mileage_CS" = c("OBFCM_ChargeSustOpr_km", "Mileage_CS"),
    
    # Fuel consumption
    "FC_Tot" = c("OBFCM_TotLifetimeFuel_l", "FC_Tot"),
    "FC_CD" = c("OBFCM_ChargeDeplFuel_l", "FC_CD"),
    "FC_CI" = c("OBFCM_ChargeIncrFuel_l", "FC_CI"),
    "FC_CS" = c("OBFCM_ChargeSustFuel_l", "FC_CS"),
    
    # Energy and CO2
    "RW_EC" = c("RW_EC", "OBFCM_RW_EC"),
    "RW_FC" = c("RW_FC", "OBFCM_RW_FC"),
    "RW_CO2" = c("RW_CO2", "OBFCM_RW_CO2"),
    "TA_EC" = c("TA_EC", "OBFCM_TA_EC"),
    "TA_FC" = c("TA_FC", "OBFCM_TA_FC"),
    "TA_CO2" = c("TA_CO2", "OBFCM_TA_CO2"),
    
    # Identifiers
    "OEM" = c("OEM", "MS_OEM", "key-oem"),
    "Model" = c("Model", "Modelup", "Model_name", "key-model"),
    "VFN" = c("VFN", "MS_VFN", "VFN_corr"),
    "Year" = c("Year", "OBFCM_ReportingPeriod", "RegistrationYear")
  )
  
  # Find and create mapped columns
  for (standard_name in names(mappings)) {
    possible_names <- mappings[[standard_name]]
    found <- FALSE
    for (old_name in possible_names) {
      if (old_name %in% names(data)) {
        if (!standard_name %in% names(data) || standard_name != old_name) {
          data[[standard_name]] <- data[[old_name]]
          if (standard_name != old_name) {
            cat("Mapped:", old_name, "->", standard_name, "
")
          }
        }
        found <- TRUE
        break
      }
    }
  }
  
  return(data)
}

# ==============================================================================
# VALIDATION STEP 1: CS Invalid
# ==============================================================================
