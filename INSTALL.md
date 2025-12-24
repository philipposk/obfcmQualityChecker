# Installation Instructions

## For R Package Users

### From GitHub (Recommended)

```r
# Install devtools if not already installed
if (!require("devtools")) install.packages("devtools")

# Install obfcmQualityChecker
devtools::install_github("philipposk/obfcmQualityChecker")

# Load the package
library(obfcmQualityChecker)
```

### Manual Installation

1. Clone the repository:
```bash
git clone https://github.com/philipposk/obfcmQualityChecker.git
cd obfcmQualityChecker
```

2. Install dependencies:
```r
install.packages(c("data.table", "dplyr", "ggplot2", "knitr", "rmarkdown", 
                   "DT", "tidyr", "readr", "stringr"))
```

3. Build and install:
```r
devtools::install()
```

## For Standalone Users

1. Download `OBFCM_Data_Quality_Checker_STANDALONE.R`
2. Source it in R:
```r
source("OBFCM_Data_Quality_Checker_STANDALONE.R")
```

## Dependencies

The package requires:
- R >= 4.0.0
- data.table >= 1.14.0
- dplyr >= 1.0.0
- ggplot2 >= 3.3.0
- knitr >= 1.30
- rmarkdown >= 2.5
- DT >= 0.17
- tidyr >= 1.1.0
- readr >= 1.4.0
- stringr >= 1.4.0

Optional (for development):
- testthat >= 3.0.0
- devtools >= 2.3.0
- roxygen2 >= 7.1.0
