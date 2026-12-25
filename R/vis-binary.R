#' Visualise binary values
#'
#'
#' @param data a data.frame
#' @param col_zero colour for zeroes, default is "salmon"
#' @param col_one colour for ones, default is "steelblue2"
#' @param col_na colour for NA, default is "grey90"
#' @param order optional character vector of the order of variables
#'
#' @return a ggplot plot of the binary values
#'
#' @examples
#' vis_binary(dat_bin)
#'
#' # changing order of variables
#' # create numeric names
#' df <-  setNames(dat_bin, c("1.1", "8.9", "10.4"))
#' df
#'
#' # not ideal
#' vis_binary(df)
#' # good - specify the original order
#' vis_binary(df, order = names(df))
#' @export
vis_binary <- function(
  data,
  col_zero = "salmon",
  col_one = "steelblue2",
  col_na = "grey90",
  order = NULL
) {
  test_if_all_binary(data)

  data |>
    vis_gather_() |>
    dplyr::mutate(value = vis_extract_value_(data)) |>
    dplyr::mutate(
      valueType = factor(valueType),
      value = forcats::as_factor(value),
      variable = forcats::fct_relevel(variable, order)
    ) |>
    vis_create_() +
    # change the limits etc.
    ggplot2::guides(fill = ggplot2::guide_legend(title = "Value")) +
    # add info about the axes
    ggplot2::scale_x_discrete(position = "top") +
    ggplot2::scale_fill_manual(
      # named, so the colours do not depend on which value comes first
      values = c(
        "0" = col_zero,
        "1" = col_one,
        "FALSE" = col_zero,
        "TRUE" = col_one
      ),
      # the default limits give a warning for zero rows
      limits = force,
      na.value = col_na
    )
}
