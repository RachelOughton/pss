#' Propensity score data frame
#'
#' @description
#' [propscores()] generates a data frame of propensity score estimates from study / trial data, to be used in the propensity score sampling method, using the Bayes Theorem factorisation of the propensity score
#' \deqn{p(Z=1 \mid x) = \frac{p(x \mid Z=1) p(Z=1)}{p(x)}}{p(Z=1 | x) = p(x | Z=1)p(Z=1) / p(x)}
#'
#'
#' where \eqn{x} denotes the covariates, \eqn{Z=1} indicates receiving the treatment / intervention and \eqn{Z=0} indicates not receiving it.
#'
#' Of the functions listed, only [propscores()] should be used directly. One of [pz1_estimate()], [pz1_rescale()] or [pz1_expectedN()] should be given (with its own argument `n_pz1`) as the `pz1_fn` argument, to determine which method is used to specify \eqn{p(Z=1)}{p(Z=1)}.
#'
#'
#' @name propscores
#' @param df A data frame containing treated group and comparison cohort data
#' @param cov_cols A character vector containing the column names of the covariates to be matched on. These should all be factor / categorical data.
#' @param arm_col The name of the column indicating which rows are treated cases and which are comparison cases. These should be factor or character, with only two levels / options.
#' @param treated_level The value in the `arm_col` for the treated cases
#' @param pz1_fn One of the functions used to specify p(Z=1): [pz1_rescale()], [pz1_estimate()] or [pz1_expectedN()]. Each of these has one numerical argument, `n_pz1`, whose meaning depends on the function being used (see below).
#' @param n_pz1 An argument to `pz1_fn`. Its meaning depends on the function used for `pz1_fn`.
#'  - If `pz1_estimate()` is used then `n_pz1` is the estimate of \eqn{p(z=1)}
#'  - If `pz1_rescale()` is used then `n_pz1` is the desired maximum propensity score value
#'  - If `pz1_expectedN()` is used then `n_pz1` is the expected size of the matched comparison group to aim for (note that if `sampling` is `"downsample"` then the actual size may be much smaller)
#'
#' @return [propscores()] returns a data frame with a row for each combination of values of `cov_cols` and the following columns
#' - a column for each element of `cov_cols`
#' - `prop_treated`, the estimate of \eqn{p(x | Z=1)}
#' - `prop_comp`, the estimate of \eqn{p(x)}
#' - `count_comp`, the number of cases in the comparison cohort
#' - `count_treated`, the number of cases in the treated group
#' - `PropScore`, which contains the estimated propensity score
#' - Some further columns, depending on which method is used
#'
#' The data frame is assigned attributes `cov_cols`, `arm_col` and `treated_level`, storing the information for use in subsequent functions such as [matched_sample()] (if `use_attr` is set to `TRUE`).
#' @seealso [quantile_bin()], [breaks_bin()]

#' @export
#'
#' @examples
#' # Creates a propensity score data frame from `fm_data`
#' # rescaling so that the highest propensity score is 1.
#' propscores(
#'   df = fm_data,
#'   cov_cols = c("risk_ass", "category", "sus_age_bin"),
#'   arm_col = "FM_equip",
#'   treated_level = TRUE,
#'   pz1_fn = pz1_rescale(1)
#' )
#'
#' # Creates a propensity score data frame from `fm_data`
#' # setting p(Z=1) so that the expected size of the
#' # matched comparison group will be 300
#' propscores(
#'   df = fm_data,
#'   cov_cols = c("risk_ass", "category", "sus_age_bin"),
#'   arm_col = "FM_equip",
#'   treated_level = TRUE,
#'   pz1_fn = pz1_expectedN(300)
#' )
#'
#' # Creates a propensity score data frame from `fm_data`
#' # setting p(Z=1) = 0.3
#'
#' propscores(
#'   df = fm_data,
#'   cov_cols = c("risk_ass", "category", "sus_age_bin"),
#'   arm_col = "FM_equip",
#'   treated_level = TRUE,
#'   pz1_fn = pz1_estimate(0.3)
#' )
#' @importFrom rlang .data


propscores <- function(
  df,
  cov_cols,
  arm_col,
  treated_level,
  pz1_fn
) {
  df <- pss_check_data(
    df = df,
    cov_cols = cov_cols,
    arm_col = arm_col,
    treated_level = treated_level
  )
  # Put .props_fun in here, it doesn't need to be separate
  .props_fun <- function(
    df,
    cov_cols
  ) {
    df <- df |> dplyr::ungroup()
    # Try to solve no visible binding
    Arm <- count <- comb_treated <- comb_comp <- prop_treated <- prop_comp <- NULL

    ## Split dataset by arm

    df_treated <- df |> dplyr::filter(Arm == "Treated")
    df_comp <- df |> dplyr::filter(Arm == "Comparison")
    n_treated <- nrow(df_treated)
    n_comp <- nrow(df_comp)

    cov_list = cov_cols

    ## Changed to only do joint approach

    cov_df = df |>
      dplyr::group_by(dplyr::pick(tidyselect::all_of(cov_cols))) |>
      dplyr::summarise(
        comb_treated = sum(Arm == "Treated"),
        comb_comp = sum(Arm == "Comparison"),
        prop_treated = comb_treated / n_treated,
        prop_comp = comb_comp / n_comp
      ) |>
      dplyr::select(tidyselect::all_of(c(cov_cols, "prop_treated", "prop_comp")))

    ## This is probably quite ugly but it works
    # inner_text <- paste(sprintf("levels(df$%s)", cov_cols), collapse = ", ")
    # full_text <- paste0("df_probs_cov_list = expand.grid(", inner_text, ")")
    # eval(parse(text = full_text))
    # names(df_probs_cov_list) <- cov_cols
    #
    df_probs_cov_list <- do.call(
      expand.grid,
      c(
        lapply(df[cov_cols], levels),
        KEEP.OUT.ATTRS = FALSE,
        stringsAsFactors = FALSE
      )
    )

    df_out <- df_probs_cov_list
    for (covi in cov_cols){
      df_out[[covi]] = factor(df_out[[covi]], levels = levels(df[[covi]]))
    }

    df_out = dplyr::left_join(df_out, cov_df, by = cov_cols)

    df_out <- df_out |>
      dplyr::mutate(
        prop_treated = tidyr::replace_na(prop_treated, 0),
        prop_comp = tidyr::replace_na(prop_comp, 0)
      )

    ## Find ratio
    df_out$ratio <- df_out$prop_treated / df_out$prop_comp
    #trying to solve NaN issues in joint approach- needs to be row-wise!
    df_out$ratio[(df_out$prop_treated==0)&(df_out$prop_comp==0)] = 0

    ## Find count_comp, which we will need later
    df_comp <- df |> dplyr::filter(Arm == "Comparison")
    df_treated <- df |> dplyr::filter(Arm == "Treated")

    df_count_comp <- df_comp |>
      dplyr::group_by(dplyr::pick(tidyselect::all_of(cov_cols)), .drop = F) |>
      dplyr::summarise(
        count_comp = dplyr::n()
      )
    df_out <- dplyr::left_join(df_out, df_count_comp, by = cov_cols)
    df_count_treated <- df_treated |>
      dplyr::group_by(dplyr::pick(tidyselect::all_of(cov_cols)), .drop = F) |>
      dplyr::summarise(
        count_treated = dplyr::n()
      )
    df_out <- dplyr::left_join(df_out, df_count_treated, by = cov_cols)
    df_out <- df_out |>
      dplyr::mutate(
        dplyr::across(
          dplyr::starts_with("count_treated"),
          ~ tidyr::replace_na(.x, 0)
        ),
        dplyr::across(
          dplyr::starts_with("count_comp"),
          ~ tidyr::replace_na(.x, 0)
        )
      )
    ## Should be fine now we don't have marginal
    df_out$ratio[(df_out$count_treated==0)&(df_out$count_comp==0)]=0

    return(df_out)
  }


  df_out <- .props_fun(df, cov_cols)

  ## Estimating propensity score given chosen method

  pz1_fun <- pz1_fn
  pz1 <- pz1_fun(df_out)
  message(sprintf("p(z=1) has been set to %g", pz1))

  df_out$PropScore <- pz1 * df_out$ratio
  attributes(df_out) <- c(
    attributes(df_out),
    list(
      cov_cols = cov_cols,
      arm_col = arm_col,
      treated_level = treated_level
    )
  )
  df_out
}


### PZ1 functions

#' @describeIn propscores Specify \eqn{p(Z=1)} using the estimate method. The argument given is the estimate used
#' @return `pz1_estimate` returns a function that returns an estimate of \eqn{p(Z=1)}. The argument `n_pz1` is used as the estimate.
#' @export

pz1_estimate <- function(
  n_pz1 # the estimate to be used
) {
  pz1_fn <- function(
    df
  ) {
    if((n_pz1<=0)|(n_pz1 >=1))
      stop("When supplying an estimate for p(z=1) n_pz1 should be between 0 and 1")
    pz1 <- n_pz1
    if(pz1 < 0)
        stop(sprintf("n_pz1 should be positive but you have entered %g", n_pz1))
    return(pz1)
  }
  return(pz1_fn)
}


#' @describeIn propscores Specify \eqn{p(Z=1)} using the rescale method. The argument given is the value the largest estimated propensity score should take
#' @return `pz1_rescale` finds the value of \eqn{p(Z=1)} such that the largest propensity score will be `n_pz1` (the argument given to `pz1_fn`) and returns a function that returns this estimated value of \eqn{p(Z=1)}
#' @export

pz1_rescale <- function(
  n_pz1 # the value the largest propensity score should take
) {
  pz1_fn <- function(
    df
  ) {
    if(n_pz1 < 0)
      stop(sprintf("n_pz1 should be positive but you have entered %g", n_pz1))

    df_finite <- df |> dplyr::filter(!is.infinite(.data$ratio))
    max_ratio <- max(df_finite$ratio, na.rm=TRUE)
    pz1 <- n_pz1 / max_ratio
    return(pz1)
  }
  return(pz1_fn)
}

#' @describeIn propscores Specify \eqn{p(Z=1)} using the expectedN method. The argument given should be the expected size of the matched comparison group
#' @return `pz1_expectedN` finds the value of \eqn{p(Z=1)} such that the expected size of the matched comparison group will be `n_pz1` (the argument to `pz1_fn`) and returns a function that returns this estimated value of \eqn{p(Z=1)}.
#' @export

pz1_expectedN <- function(
  n_pz1 # the expected size of the matched comparison group
) {
  pz1_fn <- function(
    df
  ) {
    if(n_pz1 < 0)
      stop(sprintf("n_pz1 should be positive but you have entered %g", n_pz1))

    ## should already have count_comp for every combination
    df_noninf <- df |> dplyr::filter(!is.infinite(.data$ratio))
    nj_rat <- df_noninf$count_comp * df_noninf$ratio
    sum_comp <- sum(nj_rat, na.rm=TRUE)

    pz1 <- n_pz1 / sum_comp

    return(pz1)
  }
  return(pz1_fn)
}
