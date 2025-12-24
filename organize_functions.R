#!/usr/bin/env Rscript
# Helper script to organize OBFCM_Data_Quality_Checker.R into package structure
# Run this after manually reviewing the original script

cat("\n")
cat("======================================================================\n")
cat("OBFCM Quality Checker - Function Organization Helper\n")
cat("======================================================================\n")
cat("\n")
cat("This script helps organize functions into package structure.\n")
cat("\n")
cat("Manual steps required:\n")
cat("1. Review paper_a_analysis/OBFCM_Data_Quality_Checker.R\n")
cat("2. Copy functions to appropriate R/ files:\n")
cat("   - R/data_loading.R: File handling functions\n")
cat("   - R/quality_checks.R: Quality check functions\n")
cat("   - R/pattern_detection.R: Pattern detection\n")
cat("   - R/validation_steps.R: Validation steps\n")
cat("   - R/reports.R: Report generation\n")
cat("   - R/menus.R: Interactive menus\n")
cat("3. Add roxygen2 documentation\n")
cat("4. Run: devtools::document()\n")
cat("\n")
