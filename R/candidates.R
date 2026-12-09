#' Summarise balance and size of matched samples for a vector of seeds
#'
#'
#' @description [candidates()] runs [matched_sample()] for each seed value in `seeds`, and summarises the size and balance of each candidate matched dataset.
#'
#' The sizes of the comparison and treated groups for each candidate dataset are given in columns `n_comp` and `n_int`, and the balance is assessed using the standardised mean difference (SMD). Balance can be assessed for marginally for numerical and categorical covariates, and for interactions of categorical covariates.
#'
#' The arguments `sampling` and `drop_unmatched` are passed on to [matched_sample()] to determine how the propensity score sampling approach is performed.
#'
#'
#' @name candidates
#' @param df A data frame from which to generate matched samples
#' @param propscores A data frame (created by [propscores()], or with the same format) giving a propensity score (in column `PropScore`) for every covariate being matched on
#' @param seeds A vector of random seeds to be used
#' @param smd_cols A character vector of columns for which to assess balance. This can be the same as `cov_cols` but it doesn't have to be
#' @param smd_order An integer denoting the highest order of interaction for which to calculate the standardised mean difference (SMD) for categorical covariates
#' @param sampling character. What should happen when there aren't enough comparison cases to cover the treated cases. Should be one of `repeat` (to repeat-sample the comparison cases) and `downsample` (to drop treated cases)
#' @param drop_unmatched logical. Passed to [matched_sample()]. Should cases in the intervention/treated group be dropped if there are no equivalent cases in the comparison cohort to sample from?

#' @param use_attr logical. Should the attributes of `propscores` (set by [propscores()]) be used to specify `cov_cols`, `arm_col` and `intervention_level`? Default `TRUE`
#' @param cov_cols (only specify if `use_attr == FALSE`) A character vector containing the column names of the covariates to be matched on. These should all be factor / categorical data.
#' @param arm_col (only specify if `use_attr == FALSE`) The name of the column indicating which rows are treated cases and which are comparison cases. These should be factor or character, with only two levels / options.
#' @param intervention_level (only specify if `use_attr == FALSE`) The value in the `arm_col` for the treatment cases

#' @return [candidates()] returns a data frame with a row for each random seed and columns
#' - seed
#' - `n_int`: the number of treated / intervention cases included in the matched sample for that seed
#' - `n_comp`: the number of comparison cases included in the matched sample for that seed
#' - `SMD_...`: column for each covariate and covariate interaction, giving the calculated SMD, found using [smd::smd()]
#' - `max_SMD`: the row-wise maximum SMD value

#' @export
#' @seealso [matched_sample()], [expand_matched_df()]
#'
#' @examples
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
#' ## for each seed in the vector `seeds`. [candidates()] calls
#' ## [matched_sample()] each time it does this, and we specify that
#' ## it should downsample the intervention cases (`sampling = "downsample"`)
#' ## rather than repeat-sampling from the comparison cases.
#' ## In the output of [candidates()] we include SMD values for
#' ## four variables and include interactions up to order 3. Because
#' ## `suspect_age` is numeric it will not be included in the interactions.
#'
#' candidates(
#'   df = fm_data,
#'   propscores = eg_exp300,
#'   seeds = 1:20,
#'   smd_cols = c("suspect_age", "category", "risk_ass", "sus_age_bin"),
#'   smd_order = 3,
#'   sampling = "downsample"
#' )
#'
#' @importFrom rlang .data


## For C-stat, do a min and max case (not sure completely how right now)

candidates <- function(
  df,
  propscores,
  seeds,
  smd_cols,
  smd_order,
  sampling = "repeat",
  drop_unmatched = FALSE,
  use_attr = TRUE,
  cov_cols = NULL,
  arm_col = NULL,
  intervention_level = NULL
) {
  n_seeds <- length(seeds)
  propscores = dplyr::ungroup(propscores)
  if(n_seeds == 0)
    stop("Please supply a vector of seeds of length at least one")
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

  if(length(smd_cols) == 0)
    stop("Please supply a vector of covariate names for which to find the SMD")
  if(any(!(smd_cols %in% names(df)))){
    smd_not_df = smd_cols[!(smd_cols %in% names(df))]
    stop(sprintf("The following elements of smd_cols are not columns in df: %s", paste(smd_not_df, collapse = ",")))
  }
  if(any(!(smd_cols %in% cov_cols))){
    smd_not_cov = smd_cols[!(smd_cols %in% cov_cols)]
    for (smd_i in smd_not_cov){
      if(is.numeric(df[[smd_i]])){
        if(length(unique(df[[smd_i]])) < 10){
          df[[smd_i]] = as.factor(df[[smd_i]])
          message(
            sprintf(
              "Column %s has been coerced to a factor with %g levels",
              smd_i, length(unique(df[[smd_i]]))
            )
          )
        }
      }
    }
  }
  if(smd_order > length(smd_cols))
    stop("`smd_order` should not be greater than the number of covariates in `smd_cols`")
  if(!((smd_order > 0)&(smd_order %% 1 == 0))){
    stop("`smd_order` must be a positive integer")
  }

  ## Check some things specific to candidates (lots will be checked by matched_sample)
  df_out <- data.frame(
    seed = seeds,
    n_int = rep(NA, n_seeds),
    n_comp = rep(NA, n_seeds)
  )
  smd_linear_names <- sprintf("SMD_%s", smd_cols)
  for (name in smd_linear_names) {
    df_out[[name]] <- NA
  }
  if (smd_order > length(smd_cols)) {
    stop("You can't have smd_order greater than the length of smd_cols.")
  }

  smd_col_classes <- df |>
    dplyr::select(tidyselect::all_of(smd_cols)) |>
    lapply(class) |>
    unlist()
  ## Removes grouping variable, which was messing up example
  smd_col_classes = smd_col_classes[names(smd_col_classes) %in% smd_cols]
  if ((any(!(smd_col_classes %in% c("factor", "character")))) & (smd_order > 1)) {
    message(sprintf(
      "The interaction SMD will not include %s as it does not have class factor or character",
      paste(smd_cols[!(smd_col_classes %in% c("factor", "character"))], collapse = ", ")
    ))
  }
  smd_int_cols <- smd_cols[smd_col_classes %in% c("factor", "character")]

  if (length(seeds) > 10) {
    prog_ints <- round((1:10) * (length(seeds) / 10))
    prog_perc <- (1:10) * 10
  }

#  for (j in 1:length(seeds)) {
  for (j in seq_along(seeds)){
    if (length(seeds) >= 20) {
      if (j %in% prog_ints) {
        message(sprintf("%g percent complete", prog_perc[prog_ints == j]))
      }
    }
    df_j <- matched_sample(
      df = df,
      propscores = propscores,
      cov_cols = cov_cols,
      use_attr = FALSE, # since the attributes have aleady been used
      arm_col = arm_col,
      intervention_level = intervention_level,
      seed = seeds[j],
      sampling = sampling,
      drop_unmatched = drop_unmatched
    ) |> suppressMessages()
    df_j <- df_j |> expand_matched_df() |> dplyr::ungroup()

    ## Need to do the match and make an expanded df!!
    df_out$n_int[j] <- sum(df_j$Arm == "Intervention")
    df_out$n_comp[j] <- sum(df_j$Arm == "Comparison")
    for (i in 1:length(smd_cols)) {
      df_out[[smd_linear_names[i]]][j] <- smd::smd(
        x = df_j[[smd_cols[[i]]]],
        g = df_j$Arm,
        na.rm=TRUE
      )$estimate
    }

    order <- 2
    ## Do we want square and cubes of things? Let's say not
    ## Have I renamed something inside the loop that then breaks something?
    ## Need to think carefully about higher order interactions - smd_int and smd_cols
    while (order <= smd_order) {
      eg_list <- list()
      for (l in 1:order) {
        eg_list[[l]] <- smd_int_cols
      }
      eg_smd <- do.call(expand.grid, eg_list)
      eg_smd <- apply(eg_smd, c(1, 2), as.character)

      eg_smd_sorted <- as.data.frame(t(apply(eg_smd, 1, sort))) ## To keep it in the same aspect ratio
      eg_smd_sorted <- unique(eg_smd_sorted)
      n_unique <- sapply(1:nrow(eg_smd_sorted), function(i) {
        length(unique(as.character(eg_smd_sorted[i, ])))
      })
      eg_smd_sorted <- eg_smd_sorted[n_unique == ncol(eg_smd_sorted), ]
      smd_int_prev <- eg_smd_sorted # to pass onto next order, if there is one

#      for (k in 1:nrow(eg_smd_sorted)) { # go through each interaction
      for (k in seq_len(nrow(eg_smd_sorted))) { # go through each interaction
        SMD_name_k <- sprintf("SMD_%s", paste(eg_smd_sorted[k, ], collapse = ".")) # name of new column
        ## Next line is the one throwing the warning about grouping variables
        df_int_k <- df_j |> dplyr::select(tidyselect::all_of(as.character(eg_smd_sorted[k, ]))) # data for new column

        df_int_k[[SMD_name_k]] <- sapply( # create single column for interaction (to be x in smd())
          1:nrow(df_j),
          function(i) {
            # as.character turns these to numbers, but actually since it's temporary and it only matters
            # what the distributions are, I don't think that matters
            paste(as.character(df_int_k[i, ]), collapse = ".")
          }
        )
        df_int_k$Arm <- df_j$Arm # add arm (to be g in smd())
        df_out[[SMD_name_k]][j] <- smd::smd( # in the first run this adds the value to all - does it work from j=2 onwards?
          x = df_int_k[[SMD_name_k]],
          g = df_int_k$Arm,
          na.rm=TRUE
        )$estimate
      }
      order <- order + 1
    }
  }
  df_out = df_out |>
    dplyr::rowwise() |>
    dplyr::mutate(max_SMD = max(abs(dplyr::c_across(tidyselect::starts_with("SMD"))), na.rm = TRUE)) |>
    dplyr::ungroup()
  return(df_out)
}
