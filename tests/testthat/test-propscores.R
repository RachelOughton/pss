## Tests for propscores


## Test it gives correct error message when arm_col is wrong in various ways


test_that("error1",{
  expect_error(
    propscores(
      df = fm_data,
      cov_cols = c("risk_ass", "category", "sus_age_bin"),
      arm_col = "FM_equip",
      intervention_level = "banana",
      pz1_fn = pz1_expectedN(300)
    )
  )
})





## Use snapshot testing for actual output, check some values are actually correct
## by calculating 'maunally' for some combinations. Use different combos for each example


test_that("Joint, rescale to 1.5", {
  fm_data$Arm = "Intervention"
  fm_data$Arm[!(fm_data$FM_equip)] = "Comparison"
  eg_counts = fm_data |> dplyr::group_by(category, risk_ass, sus_age_bin, Arm) |> dplyr::summarise(n=dplyr::n())
  eg_counts = na.omit(eg_counts)
  n_int = sum(eg_counts[["n"]][eg_counts$Arm == "Intervention"])
  n_comp = sum(eg_counts[["n"]][eg_counts$Arm == "Comparison"])

  df_tcd_h_u29 = eg_counts |>
    dplyr::filter(category == "Theft / CD") |>
    dplyr::filter(risk_ass == "HIGH") |>
    dplyr::filter(sus_age_bin == "Under 29")

  df_vso_h_29 = eg_counts |>
    dplyr::filter(category == "Violent/Sexual") |>
    dplyr::filter(risk_ass == "HIGH") |>
    dplyr::filter(sus_age_bin == "29-32")


  ps_test1 =propscores(
    df = fm_data,
    cov_cols = c("risk_ass", "category", "sus_age_bin"),
    arm_col = "FM_equip",
    intervention_level = TRUE,
    pz1_fn = pz1_rescale(1)
  )

  expect_snapshot(
    ps_test1
  )

  expect_equal(
    sum(ps_test1$prop_int),
    1
  )
  expect_equal(
    sum(ps_test1$prop_comp),
    1
  )

  ## Test some specific values

  ### Theft/CD, HIGH, Under 29
  expect_equal(
    ps_test1$prop_int[
      (ps_test1$category == "Theft / CD")&
        (ps_test1$risk_ass == "HIGH")&
        (ps_test1$sus_age_bin == "Under 29")],
    df_tcd_h_u29$n[df_tcd_h_u29$Arm == "Intervention"] / n_int
  )

  # This doesn't work because there is no comparison row for this combo
  expect_equal(
    ps_test1$prop_comp[
      (ps_test1$category == "Theft / CD") &
        (ps_test1$risk_ass == "HIGH") &
        (ps_test1$sus_age_bin == "Under 29")
    ],
    df_tcd_h_u29$n[df_tcd_h_u29$Arm == "Comparison"] / n_comp
  )
  expect_equal(
    ps_test1$ratio[
      (ps_test1$category == "Theft / CD")&
        (ps_test1$risk_ass == "HIGH")&
        (ps_test1$sus_age_bin == "Under 29")],

    (df_tcd_h_u29$n[df_tcd_h_u29$Arm == "Intervention"] / n_int) /
      (df_tcd_h_u29$n[df_tcd_h_u29$Arm == "Comparison"] / n_comp)
  )

  ### Violent / sexual, HIGH, 29-32
  expect_equal(
    ps_test1$prop_int[
      (ps_test1$category == "Violent/Sexual")&
        (ps_test1$risk_ass == "HIGH")&
        (ps_test1$sus_age_bin == "29-32")],
    df_vso_h_29$n[df_vso_h_29$Arm == "Intervention"] / n_int
  )

  expect_equal(
    ps_test1$prop_comp[
      (ps_test1$category == "Violent/Sexual")&
        (ps_test1$risk_ass == "HIGH")&
        (ps_test1$sus_age_bin == "29-32")],
    df_vso_h_29$n[df_vso_h_29$Arm == "Comparison"] / n_comp
  )

  expect_equal(
    ps_test1$ratio[
      (ps_test1$category == "Violent/Sexual")&
        (ps_test1$risk_ass == "HIGH")&
        (ps_test1$sus_age_bin == "29-32")],

    (df_vso_h_29$n[df_vso_h_29$Arm == "Intervention"] / n_int) /
      (df_vso_h_29$n[df_vso_h_29$Arm == "Comparison"] / n_comp)
  )

  ## Test propscore. Using rescale(1) so should divide all ratios by largest ratio value

  pz1_val = 1 / max(ps_test1$ratio[!is.infinite(ps_test1$ratio)])

  expect_equal(
    ps_test1$PropScore[
      (ps_test1$category == "Theft / CD")&
        (ps_test1$risk_ass == "HIGH")&
        (ps_test1$sus_age_bin == "Under 29")],
    pz1_val * (df_tcd_h_u29$n[df_tcd_h_u29$Arm == "Intervention"] / n_int) /
      (df_tcd_h_u29$n[df_tcd_h_u29$Arm == "Comparison"] / n_comp)
  )


  expect_equal(
    ps_test1$PropScore[
      (ps_test1$category == "Violent/Sexual")&
        (ps_test1$risk_ass == "HIGH")&
        (ps_test1$sus_age_bin == "29-32")],
    pz1_val * (df_vso_h_29$n[df_vso_h_29$Arm == "Intervention"] / n_int) /
      (df_vso_h_29$n[df_vso_h_29$Arm == "Comparison"] / n_comp)
  )

  })




test_that("More covs (some 00), FM_equip", {
  expect_snapshot(
    propscores(
      df = fm_data,
      cov_cols = c("risk_ass", "category", "sus_age_bin", "nprev_sus_bin"),
      arm_col = "FM_equip",
      intervention_level = TRUE,
      pz1_fn = pz1_expectedN(300)
    )
  )})



## Tests if it works with character columns

fm_data_char = fm_data
fm_data_char$risk_ass = as.character(fm_data$risk_ass)
fm_data_char$category = as.character(fm_data$category)


test_that("Char, Joint, rescale to 1.5", {
  expect_snapshot(
    propscores(
      df = fm_data_char,
      cov_cols = c("risk_ass", "category", "sus_age_bin"),
      arm_col = "FM_equip",
      intervention_level = TRUE,
      pz1_fn = pz1_rescale(1)
    )
  )})


test_that("Char, List, expected N of 300 WILL HAVE CHANGED", {
  expect_snapshot(
    propscores(
      df = fm_data_char,
      cov_cols = c("risk_ass", "category", "sus_age_bin"),
      arm_col = "FM_equip",
      intervention_level = TRUE,
      pz1_fn = pz1_expectedN(300)
    )
  )})

## Suggested by chatGPT


test_that("invalid covariate groups name the missing covariate", {
  dat <- data.frame(
    Arm = factor(c("Intervention", "Comparison")),
    x = factor(c("A", "B"))
  )

  expect_error(
    propscores(
      df = dat,
      cov_cols = "missing_var",
      arm_col = "Arm",
      intervention_level = "A"
    ),
    "The following cov_col elements are missing from df: missing_var"
  )
})

### As suggested by Chat GPT

test_that("missing covariate combinations are handled correctly", {

  dat <- data.frame(
    group = c("treated", "treated", "control", "control"),
    x = factor(c("A", "A", "B", "B"),
               levels = c("A", "B"))
  )

  ps <- propscores(
    df = dat,
    cov_cols = "x",
    arm_col = "group",
    intervention_level = "treated",
    pz1_fn = pz1_rescale(1)
  )

  # There should be no missing probability estimates
  expect_false(anyNA(ps$prop_int))
  expect_false(anyNA(ps$prop_comp))

  # A occurs only in the intervention group
  expect_equal(ps$prop_comp[ps$x == "A"], 0)
  expect_true(is.infinite(ps$ratio[ps$x == "A"]))

  # B occurs only in the comparison group
  expect_equal(ps$prop_int[ps$x == "B"], 0)
  expect_equal(ps$ratio[ps$x == "B"], 0)

  # The counts should also be correct
  expect_equal(ps$count_int[ps$x == "A"], 2)
  expect_equal(ps$count_comp[ps$x == "A"], 0)
  expect_equal(ps$count_int[ps$x == "B"], 0)
  expect_equal(ps$count_comp[ps$x == "B"], 2)
})


test_that("grouped and ungrouped input give identical propensity scores", {

  dat <- data.frame(
    group = rep(c("treated", "control"), each = 4),
    cluster = rep(c("A", "B"), each = 2, times = 2),
    x = factor(c("A", "A", "B", "B",
                 "A", "B", "A", "B"))
  )

  ps_ungrouped <- propscores(
    df = dat,
    cov_cols = "x",
    arm_col = "group",
    intervention_level = "treated",
    pz1_fn = pz1_rescale(1)
  )

  ps_grouped <- propscores(
    df = dplyr::group_by(dat, cluster),
    cov_cols = "x",
    arm_col = "group",
    intervention_level = "treated",
    pz1_fn = pz1_rescale(1)
  )

  expect_equal(
    dplyr::ungroup(ps_grouped),
    dplyr::ungroup(ps_ungrouped)
  )
})



test_that("pz1_expectedN gives the requested expected comparison sample size", {

  dat <- data.frame(
    group = c(
      rep("treated", 4),
      rep("control", 8)
    ),
    x = factor(c(
      "A", "A", "B", "B",
      "A", "A", "A", "B",
      "B", "B", "B", "B"
    ))
  )

  target_N <- 6

  ps <- propscores(
    df = dat,
    cov_cols = "x",
    arm_col = "group",
    intervention_level = "treated",
    pz1_fn = pz1_expectedN(target_N)
  )

  expected_N <- sum(ps$count_comp * ps$PropScore)

  expect_equal(expected_N, target_N)
})


test_that("unobserved covariate combinations have zero probabilities", {

  dat <- data.frame(
    group = c("treated", "control", "treated", "control"),
    x = factor(c("A", "A", "B", "B"),
               levels = c("A", "B")),
    y = factor(c("A", "A", "B", "B"),
               levels = c("A", "B"))
  )

  ps <- propscores(
    df = dat,
    cov_cols = c("x", "y"),
    arm_col = "group",
    intervention_level = "treated",
    pz1_fn = pz1_rescale(1)
  )

  # A/B and B/A occur in neither group
  absent <- (ps$x == "A" & ps$y == "B") |
    (ps$x == "B" & ps$y == "A")

  expect_equal(ps$prop_int[absent], c(0, 0))
  expect_equal(ps$prop_comp[absent], c(0, 0))
  expect_equal(ps$ratio[absent], c(0, 0))
  expect_equal(ps$PropScore[absent], c(0, 0))
})


test_that("propensity scores are calculated correctly", {

  dat <- data.frame(
    group = c(
      rep("treated", 4),
      rep("control", 8)
    ),
    x = factor(c(
      "A", "A", "A", "B",
      "A", "A", "B", "B",
      "B", "B", "B", "B"
    ))
  )

  ps <- propscores(
    df = dat,
    cov_cols = "x",
    arm_col = "group",
    intervention_level = "treated",
    pz1_fn = pz1_estimate(0.25)
  )

  # p(x | Z = 1)
  expect_equal(ps$prop_int, c(0.75, 0.25))

  # p(x | Z = 0)
  expect_equal(ps$prop_comp, c(0.25, 0.75))

  # Ratio
  expect_equal(ps$ratio, c(3, 1/3))

  # Propensity score
  expect_equal(ps$PropScore, c(0.75, 1/12))
})

test_that("errors if missing data remove an entire group", {

  dat <- data.frame(
    group = c("treated", "treated", "control", "control"),
    x = c("A", "B", NA, NA)
  )

  expect_error(
    propscores(
      df = dat,
      cov_cols = "x",
      arm_col = "group",
      intervention_level = "treated",
      pz1_fn = pz1_rescale(1)
    ),
    "Both intervention and comparison groups"
  )
})
