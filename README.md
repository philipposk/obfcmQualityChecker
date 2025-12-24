# obfcmQualityChecker

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![R](https://img.shields.io/badge/R-%3E%3D%204.0-blue.svg)](https://www.r-project.org/)

Comprehensive R package for validating OBFCM (On-Board Fuel Consumption Monitoring) datasets. Includes quality checks, pattern detection, validation steps from Paper A analysis, and visualization capabilities.

## Features

### 🔍 Quality Checks
- **NA/Zero/Constant Detection**: Identifies columns with excessive missing values, zeros, or constant values
- **Low Cardinality Detection**: Flags columns with suspiciously few unique values
- **Domain Range Validation**: Validates values against physical/domain constraints

### 🎯 Pattern Detection
- **Round Numbers**: Detects suspicious round numbers (ending in 0 or 5)
- **Repetitive Sequences**: Identifies repetitive patterns that may indicate data fabrication
- **Benford's Law**: Statistical test for detecting anomalies in numeric distributions
- **Manufacturer-Specific Patterns**: Identifies manufacturer-specific data quality issues

### ✅ Validation Steps (Paper A)
All 8 validation steps from the Paper A analysis:
1. CS Invalid - Invalid Charge-Sustaining mode data
2. Missing RW_EC - Missing Real-World Energy Consumption
3. Missing OEM/Model - Missing manufacturer/model information
4. RW_EC Zero - Systematic zero reporting of RW_EC
5. VFN Issue - Vehicle Family Name validation failures
6. Physics CO2/FC - Physically implausible CO₂ or fuel consumption
7. Mileage/FC Inconsistency - Logical impossibilities
8. EDS/Energy Violation - EDS or energy values outside acceptable ranges

### 📊 Visualizations
- Quality check summary plots
- Column statistics visualizations
- Missing data pattern heatmaps
- Round numbers distribution
- Benford's Law violation charts
- Validation steps summary
- Flagged vs clean vehicle comparisons

### 📄 Reports
- **Markdown Reports**: Comprehensive reports with embedded results
- **HTML Reports**: Interactive HTML reports with tables and visualizations

### 🚀 Performance
- Handles large datasets (10M+ rows) efficiently using `data.table`
- Supports compressed file formats (ZIP, 7Z)
- Automatic file extraction and schema adaptation

## Installation

### From GitHub (Recommended)

```r
# Install devtools if not already installed
if (!require("devtools")) install.packages("devtools")

# Install obfcmQualityChecker
devtools::install_github("philipposk/obfcmQualityChecker")
```

### Manual Installation

```r
# Clone the repository
git clone https://github.com/philipposk/obfcmQualityChecker.git
cd obfcmQualityChecker

# Install dependencies
install.packages(c("data.table", "dplyr", "ggplot2", "knitr", "rmarkdown", "DT", "tidyr", "readr", "stringr"))

# Build and install
devtools::install()
```

## Quick Start

```r
library(obfcmQualityChecker)

# Load your OBFCM dataset
data <- load_data("path/to/your/obfcm_data.csv")

# Run quality checks
results <- run_quality_checks(data)

# Generate visualizations
plot_quality_summary(results)
plot_validation_steps_summary(results)

# Generate reports
generate_markdown_report(results, output_path = "quality_report.md")
generate_html_report(results, output_path = "quality_report.html")
```

## Usage Examples

### Basic Quality Check

```r
library(obfcmQualityChecker)

# Load data (supports CSV, ZIP, 7Z)
data <- load_data("obfcm_data.zip")

# Run all quality checks
results <- run_quality_checks(
  data,
  columns = "basic_package",  # or "all", "specific", or custom list
  patterns = c("round", "repetitive", "benford", "manufacturer")
)

# View summary
summary(results)
```

### Pattern Detection

```r
# Check for round numbers
round_results <- check_round_numbers(data, columns = c("RW_EC", "TA_CO2"))
plot_round_numbers_distribution(round_results)

# Check Benford's Law violations
benford_results <- check_benford_law(data, columns = "RW_EC")
plot_benford_law_violations(benford_results)
```

### Validation Steps

```r
# Run all 8 validation steps
validation_results <- run_validation_steps(data)

# Visualize results
plot_validation_steps_summary(validation_results)

# Compare flagged vs clean vehicles
plot_flagged_vs_clean(data, validation_results$step1_cs_invalid)
```

### Custom Column Selection

```r
# Use Basic Package (Paper A columns)
results <- run_quality_checks(data, columns = "basic_package")

# Use all columns
results <- run_quality_checks(data, columns = "all")

# Use specific columns
results <- run_quality_checks(data, columns = c("RW_EC", "TA_CO2", "EDS"))

# Custom columns
results <- run_quality_checks(data, columns = c("your", "custom", "columns"))
```

## Documentation

Full documentation is available in the package:

```r
# View package documentation
?obfcmQualityChecker

# View specific function documentation
?plot_quality_summary
?check_round_numbers
?run_validation_steps
```

## Vignettes

```r
# View vignettes
browseVignettes("obfcmQualityChecker")
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## Citation

If you use this package in your research, please cite:

```
Ktistakis, F. D. (2025). obfcmQualityChecker: OBFCM Data Quality Checker and Validator. 
R package version 1.0.0. https://github.com/philipposk/obfcmQualityChecker
```

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Author

**Filippos Dimitrios Ktistakis**

- GitHub: [@philipposk](https://github.com/philipposk)
- Repository: [obfcmQualityChecker](https://github.com/philipposk/obfcmQualityChecker)

## Acknowledgments

- Based on validation methodology from Paper A analysis
- Uses efficient data processing with `data.table`
- Visualization powered by `ggplot2`

## Support

For issues, questions, or contributions, please use the [GitHub Issues](https://github.com/philipposk/obfcmQualityChecker/issues) page.

