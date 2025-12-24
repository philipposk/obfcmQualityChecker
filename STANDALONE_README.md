# Standalone Version

This directory contains a standalone version of the OBFCM Data Quality Checker that includes all features including visualizations.

## Files

- `OBFCM_Data_Quality_Checker_STANDALONE.R` - Complete standalone script with visualizations
- Original script location: `paper_a_analysis/OBFCM_Data_Quality_Checker.R`

## Usage

```r
source("OBFCM_Data_Quality_Checker_STANDALONE.R")
```

## Differences from Package Version

The standalone version:
- Can be used without installation
- Includes all functions in one file
- Does not require package structure
- Perfect for quick analysis or one-time use

The package version:
- Requires installation but provides better organization
- Includes full documentation
- Supports version management
- Better for integration into workflows

## Visualization Functions Included

All visualization functions from `R/visualizations.R` are included:
- `plot_quality_summary()`
- `plot_validation_steps_summary()`
- `plot_column_statistics()`
- `plot_missing_data_patterns()`
- `plot_round_numbers_distribution()`
- `plot_benford_law_violations()`
- `plot_flagged_vs_clean()`
- `create_summary_table()`
