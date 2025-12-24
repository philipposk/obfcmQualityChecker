#' Report Generation Functions
#'
#' Functions for generating Markdown and HTML reports with embedded results.
#'
#' @name reports
NULL

#' Generate Markdown Report
#'
#' Creates a comprehensive Markdown report with embedded results.
#'
#' @param results List containing all check results
#' @param output_path Path to save the report
#' @param include_plots Whether to include plots (default: TRUE)
#' @return Path to generated report
#' @export
generate_markdown_report <- function(results, output_file) {
  cat("Generating Markdown report...
")
  
  md_content <- paste0(
    "# OBFCM Data Quality Check Report

",
    "**Generated:** ", Sys.time(), "

",
    "## Executive Summary

",
    "- **Total rows:** ", results$summary$total_rows, "
",
    "- **Total columns:** ", results$summary$total_columns, "
",
    "- **Columns checked:** ", results$summary$columns_checked, "
",
    "- **Total vehicles flagged:** ", sum(results$flags$any_flag), "
",
    "- **Clean vehicles:** ", sum(!results$flags$any_flag), "
",
    "- **Vehicles with multiple flags:** ", sum(results$flags$flag_count > 1), "

",
    
    "## Flagging Summary (8-Step System)

",
    "| Step | Description | Vehicles Flagged | Percentage |
",
    "|------|-------------|------------------|------------|
",
    "| Step 1 | CS Invalid | ", sum(results$flags$step1_cs_invalid), " | ", 
    round(sum(results$flags$step1_cs_invalid) / results$summary$total_rows * 100, 2), "% |
",
    "| Step 2 | Missing RW_EC | ", sum(results$flags$step2_missing_rw_ec), " | ", 
    round(sum(results$flags$step2_missing_rw_ec) / results$summary$total_rows * 100, 2), "% |
",
    "| Step 3 | Missing OEM/Model | ", sum(results$flags$step3_missing_oem_model), " | ", 
    round(sum(results$flags$step3_missing_oem_model) / results$summary$total_rows * 100, 2), "% |
",
    "| Step 4 | RW_EC Zero | ", sum(results$flags$step4_rw_ec_zero), " | ", 
    round(sum(results$flags$step4_rw_ec_zero) / results$summary$total_rows * 100, 2), "% |
",
    "| Step 5 | VFN Issue | ", sum(results$flags$step5_vfn_issue), " | ", 
    round(sum(results$flags$step5_vfn_issue) / results$summary$total_rows * 100, 2), "% |
",
    "| Step 6 | Physics CO2/FC | ", sum(results$flags$step6_physics_co2_fc), " | ", 
    round(sum(results$flags$step6_physics_co2_fc) / results$summary$total_rows * 100, 2), "% |
",
    "| Step 7 | Mileage/FC Inconsistency | ", sum(results$flags$step7_mileage_fc_inconsistency), " | ", 
    round(sum(results$flags$step7_mileage_fc_inconsistency) / results$summary$total_rows * 100, 2), "% |
",
    "| Step 8 | EDS/Energy Violation | ", sum(results$flags$step8_eds_energy_violation), " | ", 
    round(sum(results$flags$step8_eds_energy_violation) / results$summary$total_rows * 100, 2), "% |

"
  )
  
  # Add basic quality checks
  if (!is.null(results$na_check) && nrow(results$na_check) > 0) {
    md_content <- paste0(md_content,
      "## 1. Missing Values (NA)

",
      "Top 20 columns with most missing values:

",
      paste(knitr::kable(results$na_check %>% head(20), format = "markdown"), collapse = "
"), "

"
    )
  }
  
  if (!is.null(results$zero_check) && nrow(results$zero_check) > 0) {
    md_content <- paste0(md_content,
      "## 2. Zero Values

",
      "Top 20 columns with most zeros:

",
      paste(knitr::kable(results$zero_check %>% head(20), format = "markdown"), collapse = "
"), "

"
    )
  }
  
  # Add pattern detection results
  if (!is.null(results$round_numbers_check) && nrow(results$round_numbers_check) > 0) {
    suspicious_round <- results$round_numbers_check %>% filter(pct_ends_0_or_5 > 50)
    if (nrow(suspicious_round) > 0) {
      md_content <- paste0(md_content,
        "## 3. Round Numbers Pattern Detection

",
        "Columns with >50% round numbers:

",
        paste(knitr::kable(suspicious_round %>% head(20), format = "markdown"), collapse = "
"), "

"
      )
    }
  }
  
  # Add overrepresentation analysis
  if (!is.null(results$oem_overrepresentation) && nrow(results$oem_overrepresentation) > 0) {
    md_content <- paste0(md_content,
      "## 4. Manufacturer Overrepresentation

",
      "Top manufacturers by overrepresentation:

",
      paste(knitr::kable(results$oem_overrepresentation %>% head(20), format = "markdown"), collapse = "
"), "

"
    )
  }
  
  # Add vehicle characteristics comparison
  if (!is.null(results$characteristics_comparison) && nrow(results$characteristics_comparison) > 0) {
    md_content <- paste0(md_content,
      "## 5. Flagged vs Clean Vehicle Characteristics

",
      paste(knitr::kable(results$characteristics_comparison, format = "markdown"), collapse = "
"), "

"
    )
  }
  
  md_content <- paste0(md_content,
    "## Notes

",
    "- This report was generated using the OBFCM Data Quality Checker v2.0.0
",
    "- For questions or issues, refer to the documentation
",
    "- Schema changes are automatically detected and reported

"
  )
  
  writeLines(md_content, output_file)
  cat("Markdown report saved to:", output_file, "
")
}

#' Generate HTML Report
#'
#' Creates an interactive HTML report with tables and visualizations.
#'
#' @param results List containing all check results
#' @param output_path Path to save the report
#' @param include_plots Whether to include plots (default: TRUE)
#' @return Path to generated report
#' @export
generate_html_report <- function(results, output_file) {
  cat("Generating HTML report...
")
  
  # Save results to temp file for Rmd to access
  temp_results <- tempfile(pattern = "results_", fileext = ".rds")
  saveRDS(results, temp_results)
  
  # Create R Markdown content
  rmd_content <- paste0(
    "---
",
    "title: 'OBFCM Data Quality Check Report'
",
    "output:
",
    "  html_document:
",
    "    toc: true
",
    "    toc_depth: 3
",
    "    code_folding: hide
",
    "    theme: flatly
",
    "    highlight: tango
",
    "---

",
    "```{r setup, include=FALSE}
",
    "knitr::opts_chunk$set(echo = TRUE, warning = FALSE, message = FALSE)
",
    "library(DT)
",
    "library(ggplot2)
",
    "library(dplyr)
",
    "results <- readRDS('", temp_results, "')
",
    "```

",
    "# Executive Summary

",
    "**Report Generated:** `r Sys.time()`

",
    "- **Total rows:** ", results$summary$total_rows, "
",
    "- **Total columns:** ", results$summary$total_columns, "
",
    "- **Total vehicles flagged:** ", sum(results$flags$any_flag), "
",
    "- **Clean vehicles:** ", sum(!results$flags$any_flag), "
",
    "- **Vehicles with multiple flags:** ", sum(results$flags$flag_count > 1), "

",
    
    "## Flagging Summary

",
    "```{r flag-summary}
",
    "flag_summary <- data.frame(
",
    "  Step = 1:8,
",
    "  Description = c('CS Invalid', 'Missing RW_EC', 'Missing OEM/Model', 'RW_EC Zero',
",
    "                  'VFN Issue', 'Physics CO2/FC', 'Mileage/FC Inconsistency', 'EDS/Energy Violation'),
",
    "  Flagged = c(", paste(sum(results$flags$step1_cs_invalid), sum(results$flags$step2_missing_rw_ec),
                           sum(results$flags$step3_missing_oem_model), sum(results$flags$step4_rw_ec_zero),
                           sum(results$flags$step5_vfn_issue), sum(results$flags$step6_physics_co2_fc),
                           sum(results$flags$step7_mileage_fc_inconsistency), sum(results$flags$step8_eds_energy_violation),
                           collapse = ", "), "),
",
    "  Percentage = round(c(", paste(sum(results$flags$step1_cs_invalid), sum(results$flags$step2_missing_rw_ec),
                                    sum(results$flags$step3_missing_oem_model), sum(results$flags$step4_rw_ec_zero),
                                    sum(results$flags$step5_vfn_issue), sum(results$flags$step6_physics_co2_fc),
                                    sum(results$flags$step7_mileage_fc_inconsistency), sum(results$flags$step8_eds_energy_violation),
                                    collapse = ", "), ") / ", results$summary$total_rows, " * 100, 2)
",
    ")
",
    "DT::datatable(flag_summary, options = list(pageLength = 10))
",
    "```

"
  )
  
  # Add sections for each check
  if (!is.null(results$na_check) && nrow(results$na_check) > 0) {
    rmd_content <- paste0(rmd_content,
      "## Missing Values (NA)

",
      "```{r na-table}
",
      "DT::datatable(results$na_check %>% head(50), 
",
      "              options = list(pageLength = 25, scrollX = TRUE))
",
      "```

"
    )
  }
  
  if (!is.null(results$oem_overrepresentation) && nrow(results$oem_overrepresentation) > 0) {
    rmd_content <- paste0(rmd_content,
      "## Manufacturer Overrepresentation

",
      "```{r oem-overrep}
",
      "DT::datatable(results$oem_overrepresentation %>% head(30), 
",
      "              options = list(pageLength = 25, scrollX = TRUE))
",
      "```

"
    )
  }
  
  # Write temporary RMD file
  temp_rmd <- tempfile(fileext = ".Rmd")
  writeLines(rmd_content, temp_rmd)
  
  # Render to HTML
  tryCatch({
    render(temp_rmd, output_file = output_file, quiet = TRUE)
    cat("HTML report saved to:", output_file, "
")
  }, error = function(e) {
    cat("Error generating HTML report:", e$message, "
")
    cat("Markdown report is still available.
")
  })
}

# ==============================================================================
# INTERACTIVE MENU SYSTEM
# ==============================================================================
