#' Generate Quality Check Summary Plot
#'
#' Creates a comprehensive visualization of all quality check results.
#'
#' @param results A list containing quality check results
#' @param output_path Optional path to save the plot (default: NULL)
#' @param width Plot width in inches (default: 12)
#' @param height Plot height in inches (default: 8)
#' @param dpi Resolution for saved plots (default: 300)
#'
#' @return A ggplot2 object
#' @export
plot_quality_summary <- function(results, output_path = NULL, 
                                 width = 12, height = 8, dpi = 300) {
  if (!requireNamespace("ggplot2", quietly = TRUE)) {
    stop("ggplot2 package is required for visualizations")
  }
  
  # Prepare data for plotting
  summary_data <- data.frame(
    Check = character(),
    Issues = numeric(),
    stringsAsFactors = FALSE
  )
  
  if (!is.null(results$na_check) && nrow(results$na_check) > 0) {
    summary_data <- rbind(summary_data, 
      data.frame(Check = "NA Values", Issues = sum(results$na_check$na_count, na.rm = TRUE)))
  }
  
  if (!is.null(results$zero_check) && nrow(results$zero_check) > 0) {
    summary_data <- rbind(summary_data,
      data.frame(Check = "Zero Values", Issues = sum(results$zero_check$zero_count, na.rm = TRUE)))
  }
  
  if (!is.null(results$constant_check) && nrow(results$constant_check) > 0) {
    summary_data <- rbind(summary_data,
      data.frame(Check = "Constant Columns", Issues = nrow(results$constant_check)))
  }
  
  if (nrow(summary_data) == 0) {
    warning("No quality check results to plot")
    return(NULL)
  }
  
  p <- ggplot2::ggplot(summary_data, ggplot2::aes(x = Check, y = Issues, fill = Check)) +
    ggplot2::geom_bar(stat = "identity") +
    ggplot2::theme_minimal() +
    ggplot2::labs(
      title = "Quality Check Summary",
      x = "Check Type",
      y = "Number of Issues",
      fill = "Check Type"
    ) +
    ggplot2::theme(
      axis.text.x = ggplot2::element_text(angle = 45, hjust = 1),
      legend.position = "none"
    ) +
    ggplot2::scale_fill_viridis_d()
  
  if (!is.null(output_path)) {
    ggplot2::ggsave(output_path, p, width = width, height = height, dpi = dpi)
  }
  
  return(p)
}

#' Plot Validation Steps Summary
#'
#' Creates a visualization summarizing all validation step results.
#'
#' @param results List containing validation step results
#' @param output_path Optional path to save the plot
#' @param width Plot width (default: 12)
#' @param height Plot height (default: 8)
#' @param dpi Resolution (default: 300)
#'
#' @return A ggplot2 object
#' @export
plot_validation_steps_summary <- function(results, output_path = NULL,
                                         width = 12, height = 8, dpi = 300) {
  if (!requireNamespace("ggplot2", quietly = TRUE)) {
    stop("ggplot2 package is required")
  }
  
  step_names <- c(
    "Step 1: CS Invalid",
    "Step 2: Missing RW_EC",
    "Step 3: Missing OEM/Model",
    "Step 4: RW_EC Zero",
    "Step 5: VFN Issue",
    "Step 6: Physics CO2/FC",
    "Step 7: Mileage/FC Inconsistency",
    "Step 8: EDS/Energy Violation"
  )
  
  step_counts <- numeric(8)
  for (i in 1:8) {
    step_key <- paste0("step", i)
    if (step_key %in% names(results)) {
      if (is.logical(results[[step_key]])) {
        step_counts[i] <- sum(results[[step_key]], na.rm = TRUE)
      } else if (is.data.frame(results[[step_key]])) {
        step_counts[i] <- nrow(results[[step_key]])
      }
    }
  }
  
  step_df <- data.frame(
    Step = step_names,
    Flagged = step_counts
  )
  
  p <- ggplot2::ggplot(step_df, ggplot2::aes(x = reorder(Step, Flagged), y = Flagged, fill = Flagged)) +
    ggplot2::geom_bar(stat = "identity") +
    ggplot2::coord_flip() +
    ggplot2::theme_minimal() +
    ggplot2::labs(
      title = "Validation Steps Summary - Flagged Vehicles",
      x = "Validation Step",
      y = "Number of Flagged Vehicles",
      fill = "Count"
    ) +
    ggplot2::scale_fill_viridis_c() +
    ggplot2::theme(legend.position = "none")
  
  if (!is.null(output_path)) {
    ggplot2::ggsave(output_path, p, width = width, height = height, dpi = dpi)
  }
  
  return(p)
}
