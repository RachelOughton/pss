#' Form a matched sample
#'
#' @description
#' [matched_sample()] uses propensity score sampling to generate a matched sample for a dataset containing covariate data for two groups (treated / intervention and comparison). The data frame returned by [matched_sample()] has the same number of rows as `df` and an extra column `include`, indicating how many times each row is included in the matcehd dataset. To format the matched dataset for use in any subsequent analysis, use [expand_matched_df()].
#'
#' @name matched_sample
#' @param df A data frame containing treated / intervention group and comparison cohort data.
#' @param propscores A data frame with a column for each variable in `cov_cols` and a `PropScore` column giving the estimated propensity score for each combination of their levels. This should (usually) have been created by [propscores()] using `df` as input. `PropScore` must be numeric, but can be infinite. This indicates that there are treated cases with this combination of covariate values, but no comparison cases. `drop_unmatched` determines how such cases are sampled.
#' @param seed The random seed to be used, for reproducibility
#' @param sampling character. What should happen when there aren't enough comparison cases to cover the treated cases (indicated by a propensity score greater than one). Should be one of `repeat` and `downsample`. If `sampling == "repeat"` then all treated cases will be kept and comparison cases will be sampled with replacement. If `sampling == "downsample` then comparison cases are included at most once and some treated cases will be dropped to achieve balance.
#' @param drop_unmatched logical. Should cases in the intervention/treated group be dropped if there are no equivalent cases in the comparison cohort to sample from?
#' @param use_attr logical. Should the attributes of `propscores` (set by [propscores()]) be used to specify `cov_cols`, `arm_col` and `intervention_level`?
#' @param cov_cols (only specify if `use_attr == FALSE`) A character vector containing the column names of the covariates to be matched on. These should all be factor / categorical data.
#' @param arm_col (only specify if `use_attr == FALSE`) The name of the column indicating which rows are treated cases and which are comparison cases. These should be factor or character, with only two levels / options.
#' @param intervention_level (only specify if `use_attr == FALSE`) The value in the `arm_col` for the treatment cases
#'
#' @return [matched_sample()] returns a data frame that is an expanded form of `df`, with the same number of rows, in the same order, but with some extra columns added:
#' - `PropScore`: the propensity score for that row, from `propscores`
#' - `include`: how many copies of this row are included in the matched dataset. Zero means the row has been dropped. Values greater than one mean the row will be duplicated.
#' - `seed`: the random seed that was used. This will be the same for all rows and is included in the output for reproducibility.
#'
#' The data frame can be expanded into a usable data frame (that is, with row `i` included `include[i]` times) using [expand_matched_df()].
#'
#' [matched_sample()] will also issue messages indicating:
#'  - How many comparison cases have been repeated (and how many times) if `sampling == "repeat"`
#'   - How many intervention cases have been downsampled, if `sampling == "downsample"`
#'   - How many (if any) intervention cases have been dropped because there are no similar comparison cases to sample from, if `drop_unmatched == TRUE`
#'   - How many (if any) intervention cases have been kept even though there are no similar comparison cases to sample from, if `drop_unmatched == FALSE`
#'
#' @seealso [expand_matched_df()], [dropped_cases()], [repeat_cases()]
#' @export
#' @importFrom stats runif
#'
#' @examples
#'
#' ## First use `propscores` to create a propensity score data frame
#' ## This example specifies p(Z=1) such that the expected size of
#' ## the comparison group is 300
#'
#' eg_exp300 <- propscores(
#'   df = fm_data,
#'   cov_cols = c("risk_ass", "category", "sus_age_bin"),
#'   arm_col = "FM_equip",
#'   intervention_level = TRUE,
#'   pz1_fn = pz1_expectedN(300)
#' )
#'
#' ## Now we can use `eg_exp300` to find a matched comparison group
#' ## In this example we use the attribute information in `propscores`,
#' ## we sample from the comparison group with repeatment
#' ## and do not drop any intervention cases for which there are no
#' ## comparison cases to sample
#' match_j_exp300_repeat <- matched_sample(
#'   df = fm_data,
#'   propscores = eg_exp300,
#'   seed = 20,
#'   sampling = "repeat",
#'   drop_unmatched = FALSE
#' )
#'
#' @importFrom rlang .data
#'

matched_sample <- function(
  df,
  propscores,
  seed = NULL,
  sampling = "repeat",
  drop_unmatched = FALSE,
  use_attr = TRUE,
  cov_cols = NULL,
  arm_col = NULL,
  intervention_level = NULL
) {
  sampling_fn = function(
    df,
    propscores,
    sampling,
    drop_unmatched,
    use_attr,
    cov_cols,
    arm_col,
    intervention_level
  ){

    Arm <- include <- NULL
    ## Check this is doing what I want!
    if (!(tolower(sampling) %in% c("repeat", "downsample"))) {
      stop("Sampling should be one of `repeat` or `downsample`")
    }

    ## Check use_attr is being used OK

    if (use_attr) {
      if (any((!is.null(cov_cols)) | (!is.null(arm_col)) | (!is.null(intervention_level)))) {
        stop("You have set use_attr = TRUE, so all of cov_cols, arm_col and intervention_level should be NULL")
      }
      cov_cols <- attr(propscores, "cov_cols")
      arm_col <- attr(propscores, "arm_col")
      intervention_level <- attr(propscores, "intervention_level")
    } else if (!use_attr) {
      if (any((is.null(cov_cols)) | (is.null(arm_col)) | (is.null(intervention_level)))) {
        stop("You have set use_attr to FALSE so cov_cols, arm_col and intervention_level must all be specified")
      }
    }

    df <- pss_check_data(
      df = df,
      cov_cols = cov_cols,
      arm_col = arm_col,
      intervention_level = intervention_level
    )

    ## Check that propscores has the right parts

    ps_df_names <- c(cov_cols, "PropScore")
    if (any(!(ps_df_names %in% names(propscores)))) {
      stop(
        sprintf(
          "propscores should contain the columns %s. It does not contain %s",
          paste(ps_df_names, collapse = ", "),
          paste(ps_df_names[!(ps_df_names %in% names(propscores))], collapse = ", ")
        )
      )
    }
    if (!is.numeric(propscores$PropScore)) {
      stop("PropScore must be numeric.")
    }
    # Not sure I need these indices
    match_col_indices <- (1:ncol(df))[names(df) %in% cov_cols]
    cov_cols <- names(df)[match_col_indices] # reorders so that names match indices
    n_covs <- length(cov_cols)
    arm_col_index <- (1:ncol(df))[names(df) == arm_col]
    ## New column for sampling results
    ## Label by 0, 1 etc. so I can include multiples this way
    df$include <- 0


    if (anyDuplicated(propscores[cov_cols])) {
      stop("There must be exactly one propensity score for each covariate combination.")
    }
    df <- dplyr::left_join(df, propscores, by = cov_cols)
    if (anyNA(df$PropScore)) {
      stop("Some rows have no corresponding propensity score.")
    }

    if (any(df$PropScore < 0)) {
      stop("Propensity scores must be non-negative.")
    }
    if (tolower(sampling) == "repeat") {
      for (i in 1:nrow(df)) {
        arm_i <- df$Arm[i]
        prob_samp_i <- as.numeric(df$PropScore[i])

        if (arm_i == "Comparison") {
          ran_i <- runif(1)
          if (prob_samp_i > 1) {
            ran_vec_i = runif(n=ceiling(prob_samp_i))
            new_ps_i = prob_samp_i / ceiling(prob_samp_i)
            df$include[i] = sum(ran_vec_i <= new_ps_i)
          } else {
            if (ran_i <= prob_samp_i) {
              df$include[i] <- 1
            }
          }
        } else if (arm_i == "Intervention") {
          ## Keep all of intervention cases (for now!)
          df$include[i] <- 1
        }
      }
      ## Create message to say how many cases are being repeated, and how many times
      df_repeat_summary <- df |>
        dplyr::filter(Arm == "Comparison") |>
        dplyr::filter(include > 1) |>
        dplyr::group_by(include) |>
        dplyr::summarise(n = dplyr::n())
      if (any(df$include > 1)) {
        for (i in 1:nrow(df_repeat_summary)) {
          message(
            sprintf(
              "%g comparison cases are being repeated %g times",
              df_repeat_summary$n[i], df_repeat_summary$include[i]
            )
          )
        }
      }
    } else if (tolower(sampling) == "downsample") {
      for (i in 1:nrow(df)) {
        arm_i <- df$Arm[i]
        prob_samp_i <- as.numeric(df$PropScore[i])

        if (arm_i == "Comparison") {
          ran_i <- runif(1)
          if (ran_i <= prob_samp_i) { ## ran_i<=1, so this includes any with prob_150_i>1 with certainty
            df$include[i] <- 1
          }
        } else if (arm_i == "Intervention") {
          ran_i <- runif(1)
          if ((prob_samp_i > 1) & (ran_i <= 1 / prob_samp_i)) { # If we need to downsample the intervention
            df$include[i] <- 1
          } else if (prob_samp_i <= 1) { # If we are instead downsampling the comparison
            df$include[i] <- 1
          }
        }
      }
      n_int_lost <- df |>
        dplyr::filter(Arm == "Intervention") |>
        dplyr::filter(include == 0) |>
        nrow()
      message(
        sprintf("%g intervention cases have beeen downsampled", n_int_lost)
      )
    }

    if (drop_unmatched) {
      ## Drop the intervention cases where there are no comparison cases to sample from
      df$include[is.infinite(df$PropScore)] <- 0
      if (sum(is.infinite(df$PropScore)) > 0) {
        message(
          sprintf(
            "%g intervention cases have been dropped because there are no comparison cases to sample",
            sum(is.infinite(df$PropScore))
          )
        )
      }
    } else {
      if (sum(is.infinite(df$PropScore)) > 0) {
        message(
          sprintf(
            "%g intervention cases have been kept even though there are no comparison cases to sample",
            sum(is.infinite(df$PropScore))
          )
        )
      }
    }

    df$seed <- seed
    attributes(df) <- c(
      attributes(df),
      list(
        cov_cols = cov_cols,
        arm_col = arm_col,
        intervention_level = intervention_level
      )
    )

    df

  }
  if (is.null(seed)) {
    sampling_fn(
      df = df,
      propscores = propscores,
      sampling = sampling,
      drop_unmatched = drop_unmatched,
      use_attr = use_attr,
      cov_cols = cov_cols,
      arm_col = arm_col,
      intervention_level = intervention_level)
  } else {
    withr::with_seed(
      seed,
      sampling_fn(
          df = df,
          propscores = propscores,
          sampling = sampling,
          drop_unmatched = drop_unmatched,
          use_attr = use_attr,
          cov_cols = cov_cols,
          arm_col = arm_col,
          intervention_level = intervention_level)
      )
  }
}
