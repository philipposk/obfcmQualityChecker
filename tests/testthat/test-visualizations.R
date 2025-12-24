# Test visualization functions

test_that("plot_quality_summary works with valid results", {
  results <- list(
    na_check = data.frame(column = c("A", "B"), na_count = c(10, 5)),
    zero_check = data.frame(column = c("A"), zero_count = c(3))
  )
  
  # Should not error
  expect_error(plot_quality_summary(results), NA)
})

test_that("plot_validation_steps_summary works", {
  results <- list(
    step1 = rep(c(TRUE, FALSE), 5),
    step2 = rep(c(FALSE, TRUE), 5)
  )
  
  expect_error(plot_validation_steps_summary(results), NA)
})
