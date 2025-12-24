# Complete Migration Guide

## Overview

The package structure is ready. Now you need to copy the actual function implementations from the original script into the package R/ files.

## Step-by-Step Migration

### 1. Copy Functions to R/ Files

Copy functions from `paper_a_analysis/OBFCM_Data_Quality_Checker.R` to:

#### R/data_loading.R
- `install_if_missing()`
- `is_compressed()`
- `extract_file()`
- `load_data()`
- `map_column_names()`

#### R/quality_checks.R
- `check_na_columns()`
- `check_zero_columns()`
- `check_constant_columns()`
- `check_low_cardinality()`
- `check_domain_ranges()`
- `check_additional_domain()`

#### R/pattern_detection.R
- `check_round_numbers()`
- `check_repetitive_sequences()`
- `check_benford_law()`
- `check_manufacturer_patterns()`

#### R/validation_steps.R
- `check_step1_cs_invalid()`
- `check_step2_missing_rw_ec()`
- `check_step3_missing_oem_model()`
- `check_step4_rw_ec_zero()`
- `check_step5_vfn_issue()`
- `check_step6_physics_co2_fc()`
- `check_step7_mileage_fc_inconsistency()`
- `check_step8_eds_energy_violation()`

#### R/reports.R
- `generate_markdown_report()`
- `generate_html_report()`

#### R/menus.R
- `get_column_selection()`
- `get_pattern_selection()`

#### R/main.R
- `main()`

### 2. Add Roxygen2 Documentation

For each function, add roxygen2 comments:

```r
#' Function Title
#'
#' Description of what the function does.
#'
#' @param param1 Description of param1
#' @param param2 Description of param2
#' @return Description of return value
#' @export
#'
#' @examples
#' \dontrun{
#' result <- my_function(data)
#' }
my_function <- function(param1, param2) {
  # Function body
}
```

### 3. Update Constants

Move constants to R/utils.R:
- `BASIC_PACKAGE_COLUMNS` (already there)
- `DOMAIN_RANGES` (already there)
- Any other constants

### 4. Generate Documentation

```r
# Install roxygen2 if needed
install.packages("roxygen2")

# Generate documentation
devtools::document()
```

This will:
- Generate NAMESPACE file
- Generate man/*.Rd files

### 5. Test Package

```r
# Load package for testing
devtools::load_all()

# Run tests
devtools::test()

# Check package
devtools::check()
```

### 6. Create Standalone Version

Copy the original script and append visualization functions:

```r
# In R console or script:
original <- readLines("paper_a_analysis/OBFCM_Data_Quality_Checker.R")
visualizations <- readLines("obfcmQualityChecker/R/visualizations.R")

# Combine
standalone <- c(original, "", "# Visualization Functions", "", visualizations)
writeLines(standalone, "obfcmQualityChecker/OBFCM_Data_Quality_Checker_STANDALONE.R")
```

### 7. Build Package

```r
# Build source package
devtools::build()

# Build binary (Windows/Mac)
devtools::build(binary = TRUE)
```

### 8. Push to GitHub

```bash
cd obfcmQualityChecker
git init
git add .
git commit -m "Initial package structure with visualizations"
git branch -M main
git remote add origin https://github.com/philipposk/obfcmQualityChecker.git
git push -u origin main
```

## Verification Checklist

- [ ] All functions copied to appropriate R/ files
- [ ] All functions have roxygen2 documentation
- [ ] devtools::document() runs successfully
- [ ] devtools::load_all() works
- [ ] devtools::test() passes
- [ ] devtools::check() passes
- [ ] Standalone version created and tested
- [ ] Package builds successfully
- [ ] Pushed to GitHub
- [ ] Website updated (already done)

## Notes

- The visualization functions in R/visualizations.R are complete and ready
- Constants in R/utils.R are ready
- Package structure follows R package best practices
- GitHub Actions CI/CD is configured
