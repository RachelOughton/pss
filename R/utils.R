#' Find table of probabilities for [propscores()]
#'
#' Find table of estimates of \eqn{p(x)}{p(x)}, \eqn{p(x|Z=1)} and their ratio. Arguments will be passed on during [propscores()]
#' @param df A data frame containing treatment group and comparison cohort data
#' @param cov_cols A character vector containing the column names of the covariates to be matched on. These should all be factor / categorical data.
#' @return [.props_fun()] returns a function that creates a data frame containing `px_int` (\eqn{p(x|Z=1)} ), `px_comp` \eqn{p(x)}{p(x)} and `ratio` (`px_int / px_comp`) for every combination of the levels of the covariates in `cov_cols`
#' @keywords internal
#' @export



.props_fun <- function(
    df,
    cov_cols
) {
  df <- df |> dplyr::ungroup()
  # Try to solve no visible binding
  Arm <- count <- comb_int <- comb_comp <- prop_int <- prop_comp <- NULL

  ## Split dataset by arm

  df_int <- df |> dplyr::filter(Arm == "Intervention")
  df_comp <- df |> dplyr::filter(Arm == "Comparison")
  n_int <- nrow(df_int)
  n_comp <- nrow(df_comp)

  cov_list = cov_cols

  ## Changed to only do joint approach

  cov_df = df |>
    dplyr::group_by(dplyr::pick(tidyselect::all_of(cov_cols))) |>
    dplyr::summarise(
      comb_int = sum(Arm == "Intervention"),
      comb_comp = sum(Arm == "Comparison"),
      prop_int = comb_int / n_int,
      prop_comp = comb_comp / n_comp
    ) |>
    dplyr::select(tidyselect::all_of(c(cov_cols, "prop_int", "prop_comp")))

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

  # df_out <- df_out |>
  #   dplyr::mutate(
  #     dplyr::across(
  #       dplyr::starts_with("p_int"),
  #       ~ tidyr::replace_na(.x, 0)
  #     ),
  #     dplyr::across(
  #       dplyr::starts_with("p_comp"),
  #       ~ tidyr::replace_na(.x, 0)
  #     )
  #   )
  df_out <- df_out |>
    dplyr::mutate(
      prop_int = tidyr::replace_na(prop_int, 0),
      prop_comp = tidyr::replace_na(prop_comp, 0)
    )

  ## Find ratio
  df_out$ratio <- df_out$prop_int / df_out$prop_comp
  #trying to solve NaN issues in joint approach- needs to be row-wise!
  df_out$ratio[(df_out$prop_int==0)&(df_out$prop_comp==0)] = 0

  ## Find count_comp, which we will need later
  df_comp <- df |> dplyr::filter(Arm == "Comparison")
  df_int <- df |> dplyr::filter(Arm == "Intervention")

  df_count_comp <- df_comp |>
    dplyr::group_by(dplyr::pick(tidyselect::all_of(cov_cols)), .drop = F) |>
    dplyr::summarise(
      count_comp = dplyr::n()
    )
  df_out <- dplyr::left_join(df_out, df_count_comp, by = cov_cols)
  df_count_int <- df_int |>
    dplyr::group_by(dplyr::pick(tidyselect::all_of(cov_cols)), .drop = F) |>
    dplyr::summarise(
      count_int = dplyr::n()
    )
  df_out <- dplyr::left_join(df_out, df_count_int, by = cov_cols)
  df_out <- df_out |>
    dplyr::mutate(
      dplyr::across(
        dplyr::starts_with("count_int"),
        ~ tidyr::replace_na(.x, 0)
      ),
      dplyr::across(
        dplyr::starts_with("count_comp"),
        ~ tidyr::replace_na(.x, 0)
      )
    )
  ## Should be fine now we don't have marginal
  df_out$ratio[(df_out$count_int==0)&(df_out$count_comp==0)]=0

  return(df_out)
}

