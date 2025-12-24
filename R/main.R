#' Main Execution Function
#'
#' Main function that orchestrates the data quality checking process.
#'
#' @export
main <- function() {
  cat(paste0(rep("=", 70), collapse = ""), "
")
  cat("OBFCM Data Quality Checker v2.0.0
")
  cat(paste0(rep("=", 70), collapse = ""), "

")
  
  # Get input file
  cat("Enter the path to your OBFCM dataset file:
")
  cat("(Supports CSV, ZIP, 7Z formats)
")
  filepath <- readline("File path: ")
  
  if (!file.exists(filepath)) {
    stop("File not found: ", filepath)
  }
  
  # Load data
  data <- load_data(filepath)
  
  
  data <- map_column_names(data)
  
  
  # Check for schema changes
  cat("
=== SCHEMA CHECK ===
")
  basic_cols_found <- sum(BASIC_PACKAGE_COLUMNS %in% names(data))
  basic_cols_total <- length(BASIC_PACKAGE_COLUMNS)
  
  if (basic_cols_found < basic_cols_total) {
    cat("Note: Dataset schema may have changed.
")
    cat("Found", basic_cols_found, "of", basic_cols_total, "expected Basic Package columns.
")
    cat("This is normal for different dataset versions (e.g., 2024 vs 2021-2023).
")
    cat("The tool will adapt automatically to available columns.

")
  }
  
  # Ask for VFN whitelist
  cat("
VFN Whitelist (optional):
")
  cat("Enter path to VFN whitelist file (Excel or CSV), or press Enter to skip:
")
  vfn_path <- readline("VFN whitelist path: ")
  if (vfn_path == "") vfn_path <- NULL
  
  # Get column selection
  columns_to_check <- get_column_selection(data)
  
  if (is.null(columns_to_check) || length(columns_to_check) == 0) {
    stop("No columns selected for checking.")
  }
  
  # Subset data to selected columns (keep all for validation steps)
  data_subset <- data[, columns_to_check, drop = FALSE]
  
  # Get pattern detection selection
  patterns <- get_pattern_selection()
  
  # Run all validation steps
  cat("
=== RUNNING ALL VALIDATION STEPS ===
")
  
  flags <- data.frame(
    step1_cs_invalid = check_step1_cs_invalid(data),
    step2_missing_rw_ec = check_step2_missing_rw_ec(data),
    step3_missing_oem_model = check_step3_missing_oem_model(data),
    step4_rw_ec_zero = check_step4_rw_ec_zero(data),
    step5_vfn_issue = check_step5_vfn_issue(data, vfn_path),
    step6_physics_co2_fc = check_step6_physics_co2_fc(data),
    step7_mileage_fc_inconsistency = check_step7_mileage_fc_inconsistency(data),
    step8_eds_energy_violation = check_step8_eds_energy_violation(data)
  )
  
  # Calculate summary
  flags$any_flag <- rowSums(flags[, 1:8]) > 0
  flags$flag_count <- rowSums(flags[, 1:8])
  
  # Basic quality checks
  cat("
=== RUNNING BASIC QUALITY CHECKS ===
")
  results <- list()
  results$summary <- list(
    total_rows = nrow(data),
    total_columns = ncol(data),
    columns_checked = length(columns_to_check)
  )
  
  results$flags <- flags
  results$na_check <- check_na_columns(data_subset)
  results$zero_check <- check_zero_columns(data_subset)
  results$constant_check <- check_constant_columns(data_subset)
  results$low_cardinality_check <- check_low_cardinality(data_subset)
  
  # Pattern detection
  numeric_cols <- names(data_subset)[sapply(data_subset, is.numeric)]
  
  if (!is.null(patterns$round_numbers)) {
    results$round_numbers_check <- check_round_numbers(data_subset, numeric_cols)
  }
  
  if (!is.null(patterns$repetitive)) {
    results$repetitive_check <- check_repetitive_sequences(data_subset, numeric_cols)
  }
  
  if (!is.null(patterns$benford)) {
    results$benford_check <- check_benford_law(data_subset, numeric_cols)
  }
  
  if (!is.null(patterns$manufacturer)) {
    results$manufacturer_check <- check_manufacturer_patterns(data)
  }
  
  # Overrepresentation analysis
  if ("OEM" %in% names(data)) {
    results$oem_overrepresentation <- calculate_overrepresentation(data, flags$any_flag, "OEM")
  }
  
  # Vehicle characteristics comparison
  results$characteristics_comparison <- compare_flagged_vs_clean(data, flags$any_flag)
  
  # Additional domain checks
  results$additional_domain <- check_additional_domain(data)
  
  # Generate reports
  cat("
=== GENERATING REPORTS ===
")
  
  timestamp <- format(Sys.time(), "%Y%m%d_%H%M%S")
  md_file <- paste0("OBFCM_Quality_Check_", timestamp, ".md")
  html_file <- paste0("OBFCM_Quality_Check_", timestamp, ".html")
  
  generate_markdown_report(results, md_file)
  generate_html_report(results, html_file)
  
  cat("
=== COMPLETE ===
")
  cat("Reports generated:
")
  cat("  - Markdown:", md_file, "
")
  cat("  - HTML:", html_file, "
")
  cat("
Summary:
")
  cat("  - Total vehicles:", results$summary$total_rows, "
")
  cat("  - Flagged vehicles:", sum(results$flags$any_flag), "
")
  cat("  - Clean vehicles:", sum(!results$flags$any_flag), "
")
  cat("  - Vehicles with multiple flags:", sum(results$flags$flag_count > 1), "
")
}

# Run main function
if (!interactive()) {
  main()
} else {
  cat("This script should be run from the command line:
")
  cat("Rscript OBFCM_Data_Quality_Checker.R
")
}
