#' Validation Steps from Paper A
#'
#' All 8 validation steps from the Paper A analysis methodology.
#'
#' @name validation_steps
NULL

#' Step 1: CS Invalid
#'
#' Checks for invalid Charge-Sustaining mode data.
#'
#' @param data Data frame to check
#' @return Logical vector indicating flagged vehicles
#' @export
check_step1_cs_invalid <- function(data) {
  cat("Step 1: Checking CS (Charge-Sustaining) Invalid...
")
  
  flags <- rep(FALSE, nrow(data))
  
  # Check Mileage_CS (may need calculation if not present)
  if (!"Mileage_CS" %in% names(data)) {
    # Try to calculate from other columns
    if ("Mileage_Tot" %in% names(data) && 
        "Mileage_CD_Eng_Off" %in% names(data) &&
        "Mileage_CD_Eng_On" %in% names(data) &&
        "Mileage_CI" %in% names(data)) {
      data$Mileage_CS <- data$Mileage_Tot - 
                         data$Mileage_CD_Eng_Off - 
                         data$Mileage_CD_Eng_On - 
                         data$Mileage_CI
      cat("Calculated Mileage_CS from other mileage columns
")
    }
  }
  
  if ("Mileage_CS" %in% names(data)) {
    flags <- flags | (data$Mileage_CS < 0 | is.na(data$Mileage_CS))
  }
  
  # Check FC_CS (may need calculation if not present)
  if (!"FC_CS" %in% names(data)) {
    # Try to calculate from other columns
    if ("FC_Tot" %in% names(data) && 
        "FC_CD" %in% names(data) &&
        "FC_CI" %in% names(data)) {
      data$FC_CS <- data$FC_Tot - data$FC_CD - data$FC_CI
      cat("Calculated FC_CS from other fuel consumption columns
")
    }
  }
  
  if ("FC_CS" %in% names(data)) {
    flags <- flags | (data$FC_CS < 0 | is.na(data$FC_CS))
  }
  
  return(flags)
}

# ==============================================================================
# VALIDATION STEP 2: Missing RW_EC
# ==============================================================================

#' Step 2: Missing RW_EC
#'
#' Checks for missing Real-World Energy Consumption.
#'
#' @param data Data frame to check
#' @return Logical vector indicating flagged vehicles
#' @export
check_step2_missing_rw_ec <- function(data) {
  cat("Step 2: Checking Missing RW_EC...
")
  
  if ("RW_EC" %in% names(data)) {
    return(is.na(data$RW_EC))
  } else {
    cat("Warning: RW_EC column not found. Skipping Step 2.
")
    return(rep(FALSE, nrow(data)))
  }
}

# ==============================================================================
# VALIDATION STEP 3: Missing OEM/Model
# ==============================================================================

#' Step 3: Missing OEM/Model
#'
#' Checks for missing manufacturer or model information.
#'
#' @param data Data frame to check
#' @return Logical vector indicating flagged vehicles
#' @export
check_step3_missing_oem_model <- function(data) {
  cat("Step 3: Checking Missing OEM/Model...
")
  
  flags <- rep(FALSE, nrow(data))
  
  # Check OEM
  if ("OEM" %in% names(data)) {
    flags <- flags | (is.na(data$OEM) | data$OEM == "")
  }
  
  # Check Model (try common model column names)
  model_cols <- c("Model", "Modelup", "Model_name")
  for (col in model_cols) {
    if (col %in% names(data)) {
      flags <- flags | (is.na(data[[col]]) | data[[col]] == "")
      break
    }
  }
  
  return(flags)
}

# ==============================================================================
# VALIDATION STEP 4: RW_EC Zero Reporting (Percentile-based)
# ==============================================================================

#' Step 4: RW_EC Zero
#'
#' Checks for systematic zero reporting of RW_EC.
#'
#' @param data Data frame to check
#' @return Logical vector indicating flagged vehicles
#' @export
check_step4_rw_ec_zero <- function(data) {
  cat("Step 4: Checking RW_EC Zero Reporting (percentile-based)...
")
  
  if (!"RW_EC" %in% names(data)) {
    cat("Warning: RW_EC column not found. Skipping Step 4.
")
    return(rep(FALSE, nrow(data)))
  }
  
  flags <- rep(FALSE, nrow(data))
  
  # Get grouping columns
  group_cols <- c()
  if ("OEM" %in% names(data)) group_cols <- c(group_cols, "OEM")
  model_cols <- c("Model", "Modelup", "Model_name")
  for (col in model_cols) {
    if (col %in% names(data)) {
      group_cols <- c(group_cols, col)
      break
    }
  }
  if ("Year" %in% names(data)) group_cols <- c(group_cols, "Year")
  
  if (length(group_cols) > 0) {
    # Case A: Systematic zero reporting (p95 == 0)
    data_grouped <- data %>%
      group_by(across(all_of(group_cols))) %>%
      summarise(
        p95_rw_ec = quantile(RW_EC, 0.95, na.rm = TRUE),
        .groups = "drop"
      )
    
    # Merge back and flag
    data <- data %>%
      left_join(data_grouped, by = group_cols)
    
    flags <- flags | (!is.na(data$p95_rw_ec) & data$p95_rw_ec == 0)
    
    # Case B: Partial zero reporting (>30% zeros)
    data_grouped2 <- data %>%
      group_by(across(all_of(group_cols))) %>%
      summarise(
        total = n(),
        zeros = sum(RW_EC == 0, na.rm = TRUE),
        share_zero = zeros / total,
        .groups = "drop"
      )
    
    data <- data %>%
      left_join(data_grouped2, by = group_cols)
    
    flags <- flags | (!is.na(data$share_zero) & data$share_zero > 0.30)
  } else {
    # Fallback: simple zero check
    flags <- flags | (data$RW_EC == 0)
  }
  
  return(flags)
}

# ==============================================================================
# VALIDATION STEP 5: VFN Issue (Optional)
# ==============================================================================

#' Step 5: VFN Issue
#'
#' Checks for Vehicle Family Name validation failures.
#'
#' @param data Data frame to check
#' @param vfn_whitelist_path Optional path to VFN whitelist
#' @return Logical vector indicating flagged vehicles
#' @export
check_step5_vfn_issue <- function(data, vfn_whitelist_path = NULL) {
  cat("Step 5: Checking VFN Issues...
")
  
  if (!"VFN" %in% names(data)) {
    cat("Warning: VFN column not found. Skipping Step 5.
")
    return(rep(FALSE, nrow(data)))
  }
  
  if (is.null(vfn_whitelist_path) || !file.exists(vfn_whitelist_path)) {
    cat("Note: VFN whitelist file not provided or not found.
")
    cat("VFN validation will be skipped. This is normal if the whitelist file is not available.
")
    return(rep(FALSE, nrow(data)))
  }
  
  # Load whitelist
  tryCatch({
    if (tools::file_ext(vfn_whitelist_path) == "xlsx") {
      if (requireNamespace("readxl", quietly = TRUE)) {
        vfn_whitelist <- readxl::read_excel(vfn_whitelist_path)
      } else {
        cat("Warning: readxl package not available. Cannot read Excel file.
")
        return(rep(FALSE, nrow(data)))
      }
    } else {
      vfn_whitelist <- read_csv(vfn_whitelist_path, show_col_types = FALSE)
    }
    
    # Get VFN column name from whitelist
    vfn_col <- names(vfn_whitelist)[1]  # Assume first column is VFN
    
    valid_vfns <- unique(vfn_whitelist[[vfn_col]])
    flags <- !(data$VFN %in% valid_vfns) & !is.na(data$VFN)
    
    cat("VFN whitelist loaded:", length(valid_vfns), "valid VFNs
")
    return(flags)
  }, error = function(e) {
    cat("Error loading VFN whitelist:", e$message, "
")
    return(rep(FALSE, nrow(data)))
  })
}

# ==============================================================================
# VALIDATION STEP 6: Physics-based CO2/FC
# ==============================================================================

#' Step 6: Physics CO2/FC
#'
#' Checks for physically implausible CO₂ or fuel consumption values.
#'
#' @param data Data frame to check
#' @return Logical vector indicating flagged vehicles
#' @export
check_step6_physics_co2_fc <- function(data) {
  cat("Step 6: Checking Physics-based CO2/FC...
")
  
  flags <- rep(FALSE, nrow(data))
  
  # Calculate FCgap_perc if not present
  if (!"FCgap_perc" %in% names(data)) {
    if ("RW_FC" %in% names(data) && "TA_FC" %in% names(data)) {
      data$FCgap_perc <<- ((data$RW_FC - data$TA_FC) / data$TA_FC) * 100
    }
  }
  
  # Check FCgap_perc > 1800
  if ("FCgap_perc" %in% names(data)) {
    flags <- flags | (!is.na(data$FCgap_perc) & data$FCgap_perc > 1800)
  }
  
  # Check TA_CO2 >= 190
  if ("TA_CO2" %in% names(data)) {
    flags <- flags | (!is.na(data$TA_CO2) & data$TA_CO2 >= 190)
  }
  
  # Check RW_CO2 > 800
  if ("RW_CO2" %in% names(data)) {
    flags <- flags | (!is.na(data$RW_CO2) & data$RW_CO2 > 800)
  }
  
  return(flags)
}

# ==============================================================================
# VALIDATION STEP 7: Mileage/FC Inconsistencies
# ==============================================================================

#' Step 7: Mileage/FC Inconsistency
#'
#' Checks for logical impossibilities in mileage and fuel consumption.
#'
#' @param data Data frame to check
#' @return Logical vector indicating flagged vehicles
#' @export
check_step7_mileage_fc_inconsistency <- function(data) {
  cat("Step 7: Checking Mileage/FC Inconsistencies...
")
  
  flags <- rep(FALSE, nrow(data))
  
  # CD engine-on: mileage=0, FC>0.1
  if ("Mileage_CD_Eng_On" %in% names(data) && "FC_CD" %in% names(data)) {
    flags <- flags | (!is.na(data$Mileage_CD_Eng_On) & !is.na(data$FC_CD) &
                      data$Mileage_CD_Eng_On == 0 & data$FC_CD > 0.1)
  }
  
  # CS zero distance: mileage=0, FC>0.1
  if ("Mileage_CS" %in% names(data) && "FC_CS" %in% names(data)) {
    flags <- flags | (!is.na(data$Mileage_CS) & !is.na(data$FC_CS) &
                      data$Mileage_CS == 0 & data$FC_CS > 0.1)
  }
  
  # CI zero distance: mileage=0, FC>3
  if ("Mileage_CI" %in% names(data) && "FC_CI" %in% names(data)) {
    flags <- flags | (!is.na(data$Mileage_CI) & !is.na(data$FC_CI) &
                      data$Mileage_CI == 0 & data$FC_CI > 3)
  }
  
  # CS large distance, zero fuel: mileage>100, FC=0
  if ("Mileage_CS" %in% names(data) && "FC_CS" %in% names(data)) {
    flags <- flags | (!is.na(data$Mileage_CS) & !is.na(data$FC_CS) &
                      data$Mileage_CS > 100 & data$FC_CS == 0)
  }
  
  return(flags)
}

# ==============================================================================
# VALIDATION STEP 8: EDS/Energy Violations
# ==============================================================================

#' Step 8: EDS/Energy Violation
#'
#' Checks for EDS or energy values outside acceptable ranges.
#'
#' @param data Data frame to check
#' @return Logical vector indicating flagged vehicles
#' @export
check_step8_eds_energy_violation <- function(data) {
  cat("Step 8: Checking EDS/Energy Violations...
")
  
  flags <- rep(FALSE, nrow(data))
  
  # EDS outside 0-100%
  if ("EDS" %in% names(data)) {
    flags <- flags | (!is.na(data$EDS) & (data$EDS < 0 | data$EDS > 100))
  }
  
  # Negative energy values
  energy_cols <- c("RW_EC", "TA_EC", "total_energy_kWh_per_100km", 
                   "ice_kWh_per_100km", "electric_kWh_per_100km")
  for (col in energy_cols) {
    if (col %in% names(data)) {
      flags <- flags | (!is.na(data[[col]]) & data[[col]] < 0)
    }
  }
  
  # Energy accounting consistency (if both ICE and electric exist)
  if ("ice_kWh_per_100km" %in% names(data) && 
      "electric_kWh_per_100km" %in% names(data) &&
      "total_energy_kWh_per_100km" %in% names(data)) {
    calculated_total <- data$ice_kWh_per_100km + data$electric_kWh_per_100km
    flags <- flags | (!is.na(calculated_total) & !is.na(data$total_energy_kWh_per_100km) &
                      abs(calculated_total - data$total_energy_kWh_per_100km) > 0.1)
  }
  
  return(flags)
}

# ==============================================================================
# ADDITIONAL DOMAIN CHECKS
# ==============================================================================

#' Additional Domain Checks
#'
#' Additional domain-specific validation checks.
#'
#' @param data Data frame to check
#' @return List of flags for additional domain issues
#' @export
check_additional_domain <- function(data) {
  # Implementation from original script
  stop("Function needs to be copied from original OBFCM_Data_Quality_Checker.R")
}
