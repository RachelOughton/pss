#' Check data
#'
#' [pss_check_data()] checks that the data frame provided is suitable. Will return either a very slightly cleaned up version, or an error message. [pss_check_data()] is called by several other functions in `pss` but should not need to be called by the user.
#' The function does the following:
#' - checks the `arm_col` column has two unique values, one of which is `intervention_level`
#' - adds an `Arm` column, with two levels ("Intervention" and "Comparison")
#' - checks the columns named in `cov_cols` are present and in a suitable form (ideally factor, but if character it will coerce to factor and give a message, and if numeric with fewer than 10 distinct values it will coerce to factor and give a message)
#' - Removes rows for which any of `cov_cols` or `arm_col` is missing.
#'
#' @name pss_check_data
#' @param df A data frame containing treatment group and comparison cohort data
#' @param cov_cols A character vector containing the column names of the covariates to be matched on. These should all be factor / categorical data, or numerical with fewer than 10 distinct values.
#' @param arm_col The name of the column indicating which rows are treated cases and which are comparison cases. These should be factor or character, with only two levels / options.
#' @param intervention_level The value in the `arm_col` for the treatment cases
#' @return `pss_check_data` returns a (possibly slightly tidied up) data frame or an error message. The data frame will have an `Arm` column with levels `Intervention` and `Comparison`.
#' @keywords internal
#' @export
#'
#' @examples
#' pss_check_data(
#'   df = fm_data,
#'   cov_cols = c("risk_ass", "category", "sus_age_bin"),
#'   arm_col = "FM_equip",
#'   intervention_level = TRUE
#' )
#' @importFrom rlang .data

pss_check_data <- function(
  df,
  cov_cols,
  arm_col,
  intervention_level
) {
  df <- df |> dplyr::ungroup()
  # Check the names exist

  if (!(any(names(df) == arm_col))) {
    stop(
      sprintf("There is no column named %s", arm_col)
    )
  }

  if (sum(cov_cols %in% names(df)) != length(cov_cols)) {
    stop(
      sprintf(
        "The following cov_col elements are missing from df: %s",
        paste(cov_cols[!(cov_cols %in% names(df))], collapse = ",")
      )
    )
  }

  if((length(cov_cols) == 0)){
    stop("No `cov_cols` have been supplied")
  }
  if(length(cov_cols) > length(unique(cov_cols)))
    stop("Some elements of `cov_cols` are duplicated")

  # Check the variables are factor variables

  if(any(is.na(df[[arm_col]]))){
    message(
      sprintf(
        "There are %g NA values in the %s column. These rows will be lost.",
        sum(is.na(df[[arm_col]])), arm_col))
    df = df |> tidyr::drop_na(tidyselect::all_of(arm_col))
  }

  arm_levels <- unlist(unique(df[, names(df) == arm_col]))
  if (length(arm_levels) != 2) {
    stop(
      sprintf(
        "The arm_col variable %s should have two unique values, but yours has %g: %s",
        arm_col, length(arm_levels), paste(arm_levels, collapse = ", ")
      )
    )
  }
  if (!any(arm_levels == intervention_level)) {
    stop(
      sprintf(
        "You have given %s as the intervention level of the column %s, but the levels in the data are %s",
        intervention_level, arm_col, paste(arm_levels, collapse = ", ")
      )
    )
  }
  comparison_level <- arm_levels[arm_levels != intervention_level]
  ## Create the correspondence between my default labels and theirs
  df$arm_given <- df[, names(df) == arm_col]
  df$Arm <- NA
  df$Arm[df$arm_given == intervention_level] <- "Intervention"
  df$Arm[df$arm_given != intervention_level] <- "Comparison"


  ## Check everything for covariates in cov_cols.
  ## Are they factor variables?
  ## Should I check for missing data?

  n_covcols <- length(cov_cols)

  for (col_i in cov_cols) {
    col_i_vec <- df[[col_i]]
    if (any(is.na(col_i_vec))) {
      message(
        sprintf(
          "There are %g NA values in the %s column. These rows will be lost.",
          sum(is.na(col_i_vec)), col_i
        )
      )
    }
    ## Check that it is factor (or could be treated as such)
    #    if(require_factor){
    if (!is.factor(col_i_vec)) {
      if (is.character(col_i_vec)) {
        col_i_fac <- as.factor(col_i_vec)
        message(
          sprintf(
            "Column %s has been coerced to a factor with %g levels",
            col_i, nlevels(col_i_fac)
          )
        )
        df[[col_i]] = col_i_fac
      } else if (is.numeric(col_i_vec)){
        if(length(unique(col_i_vec)) < 10){
          df[[col_i]] = as.factor(col_i_vec)
          message(
            sprintf(
              "Column %s has been coerced to a factor with %g levels",
              col_i, length(unique(col_i_vec))
            )
          )
        } else {
          stop(
            sprintf(
              "Covariate %s is numeric and takes %g distinct so should be binned into a factor variable",
              col_i, length(unique(col_i_vec))
            )
          )
        }
      } else {
        stop(
          sprintf(
            "Covariates should be factors, but %s is %s",
            col_i, class(col_i_vec)
          )
        )
      }
    }
    #    }
  }


  ## Need to actually lose the NAs (but only from cov_cols or arm_col)
  ## Ungroup is because my dataset was previously grouped by one of the ID variables.
  ## Hopefully testing with another dataset will show if this causes a problem
  df_cols <- df |>
    dplyr::ungroup() |>
    dplyr::select(tidyselect::all_of(c(cov_cols, arm_col)))
  any_NA <- apply(df_cols, 1, anyNA)

  df <- df[!any_NA, ]

  if (length(unique(as.character(df[[arm_col]]))) != 2) {
    stop(
      "Both intervention and comparison groups must have observations after removing missing data."
    )
  }

  return(df)
}
