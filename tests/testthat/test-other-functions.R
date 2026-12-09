
## Suggested by chat GPT, 1 Nov 2026

test_that("dropped_cases correctly counts kept and dropped intervention cases", {

  matched_df <- data.frame(
    Arm = c(
      "Intervention", "Intervention", "Intervention",
      "Intervention", "Intervention",
      "Comparison", "Comparison"
    ),
    x = factor(c("A", "A", "A", "B", "B", "A", "B")),
    include = c(1, 0, 1, 0, 0, 1, 1)
  )

  result <- dropped_cases(
    matched_df,
    use_attr = FALSE,
    cov_cols = "x"
  )

  result <- result[order(result$x), ]

  expect_equal(result$n_dropped, c(1, 2))
  expect_equal(result$n_kept, c(2, 0))
})

test_that("repeat_cases handles data with no repeated cases", {

  matched_df <- data.frame(
    Arm = c(
      "Intervention", "Intervention",
      "Comparison", "Comparison"
    ),
    x = factor(c("A", "B", "A", "B")),
    include = c(1, 1, 1, 1)
  )

  result <- expect_no_warning(
    repeat_cases(
      matched_df,
      use_attr = FALSE,
      cov_cols = "x"
    )
  )

  expect_equal(nrow(result), 0)
})

## Bins

test_that("quantile_bin works with two bins", {

  dat <- data.frame(x = 1:4)

  result <- quantile_bin(
    df = dat,
    cols = "x",
    nbins = 2,
    digits = 1
  )

  expect_true(is.factor(result$x_binned))
  expect_equal(nlevels(result$x_binned), 2)
  expect_false(anyNA(result$x_binned))
})

test_that("quantile_bin handles different numbers of bins", {

  dat <- data.frame(
    x = 1:20,
    y = 1:20
  )

  result <- quantile_bin(
    df = dat,
    cols = c("x", "y"),
    nbins = c(2, 4),
    digits = 1
  )

  expect_equal(nlevels(result$x_binned), 2)
  expect_equal(nlevels(result$y_binned), 4)
})

test_that("breaks_bin works with a single break", {

  dat <- data.frame(x = 1:4)

  result <- breaks_bin(
    df = dat,
    col = "x",
    breaks = 2
  )

  expect_equal(
    as.character(result$x_binned),
    c("Under 2", "2 and over", "2 and over", "2 and over")
  )
})

test_that("quantile_bin handles tied values", {

  dat <- data.frame(x = rep(c(1, 2, 3), each = 10))

  expect_message(
    result <- quantile_bin(
      df = dat,
      cols = "x",
      nbins = 4
    )
  )

  expect_false(anyNA(result$x_binned))
})
