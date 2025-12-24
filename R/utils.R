#' Package Utilities and Constants
#'
#' @name utils
#' @keywords internal
NULL

#' Basic Package Columns
#'
#' Columns used in Paper A analysis
#'
#' @export
BASIC_PACKAGE_COLUMNS <- c(
  # Energy and consumption
  "RW_EC", "TA_EC", "RW_CO2", "TA_CO2", "FC_Tot", "FC_CS",
  # EDS and range
  "EDS", "AER", "Electric_range",
  # Vehicle characteristics
  "Mass", "Engine_Displacement", "Engine_Power",
  # Mileage
  "Mileage_Tot", "Mileage_CS",
  # Identifiers
  "OEM", "Model", "VFN", "Year"
)

#' Domain-Specific Validation Ranges
#'
#' Physical and domain constraints for OBFCM data
#'
#' @export
DOMAIN_RANGES <- list(
  EDS = c(0, 100),
  AER = c(0, 200),
  Electric_range = c(0, 140),  # Updated: 140 km max for PHEVs
  Mass = c(500, 5000),
  RW_EC = c(0, 200),
  TA_CO2 = c(0, 101),  # Updated: 101 g/km max for PHEVs
  RW_CO2 = c(0, 800),
  FC_CS = c(0, 20),
  Mileage_Tot = c(0, 500000)
)

#' Install Missing Packages
#'
#' @param packages Vector of package names
#' @keywords internal
install_if_missing <- function(packages) {
  for (pkg in packages) {
    if (!requireNamespace(pkg, quietly = TRUE)) {
      cat("Installing", pkg, "...\n")
      install.packages(pkg, dependencies = TRUE)
    }
  }
}
