#' Take the fingerprint of a data.frame - find the class or return NA
#'
#' `fingerprint` is an internal function that takes the "fingerprint" of a
#'   dataframe, and currently replaces the contents (x) with the class of a
#'   given object, unless it is missing (coded as `NA`), in which case it leaves
#'   it as `NA`. The name "fingerprint" is taken from the csv-fingerprint, of
#'   which the package, `visdat`, is based upon
#'
#' @param x a vector
#' @keywords internal
#' @noRd
#'
fingerprint <- function(x) {
  # is the data missing?
  data_missing <- !is.list(x)
  if (data_missing) {
    ifelse(
      is.na(x),
      # yes? Leave as is NA
      yes = NA,
      # no? make that value no equal to the class of this cell.
      no = glue::glue_collapse(class(x), sep = "\n")
    )
  } else {
    ifelse(
      purrr::map_lgl(x, \(x) length(x) == 0),
      # yes? Leave as is NA
      yes = NA,
      # no? make that value no equal to the class of this cell.
      no = glue::glue_collapse(class(x), sep = "\n")
    )
  }
} # end function

#' Run fingerprint on a dataframe
#'
#' @param x data frame
#'
#' @return data frame with column types and NA values
#' @noRd
#' @note internal
fingerprint_df <- function(x) {
  purrr::map_df(x, fingerprint)
}


#' (Internal) Gather rows into a format appropriate for grid visualisation
#'
#' @param x a dataframe
#'
#' @return data.frame gathered to have columns "variables", "valueType", and a
#'   row id called "rows".
#' @keywords internal
#' @noRd
#'
vis_gather_ <- function(x) {
  x |>
    dplyr::mutate(rows = dplyr::row_number()) |>
    tidyr::pivot_longer(
      cols = -rows,
      names_to = "variable",
      values_to = "valueType",
      values_transform = list(valueType = as.character)
    ) |>
    dplyr::arrange(rows, variable, valueType)
}

#' (Internal) Add values of each row as a column
#'
#' This adds information about each row, so that when called by plotly, the
#'   values are made visible on hover. Warnings are suppressed because `tidyr`
#'   gives a warning about type coercion, which is fine.
#'
#' @param x dataframe created from `vis_gather_`
#'
#' @return the x dataframe with the added column `value`.
#' @noRd
#' @keywords internal
#'
vis_extract_value_ <- function(x) {
  data_longer <- tidyr::pivot_longer(
    data = x,
    cols = dplyr::everything(),
    names_to = "variable",
    values_to = "value",
    values_transform = list(value = as.character)
  )

  data_longer$value
}

#' (Internal) Create a boilerplate for visualisations of the `vis_` family
#'
#' @param x a dataframe in longformat as transformed by `vis_gather_` and
#'   `vis_extract_value`.
#'
#' @return a ggplot object
#' @keywords internal
#' @noRd
#'
vis_create_ <- function(x) {
  ggplot2::ggplot(
    data = x,
    ggplot2::aes(
      x = variable,
      y = rows,
      # text assists with plotly mouseover
      text = value
    )
  ) +
    ggplot2::geom_raster(ggplot2::aes(fill = valueType), show.legend = TRUE) +
    ggplot2::theme_minimal() +
    ggplot2::theme_sub_axis_x(
      text = ggplot2::element_text(angle = 45, vjust = 0, hjust = 0)
    ) +
    ggplot2::labs(x = "", y = "Observations") +
    # flip the axes
    ggplot2::scale_y_reverse() +
    ggplot2::guides(colour = "none")
}

#' (Internal) Fill scale giving every type in the data a colour
#'
#' Common types always get the same colour. Any other type, such as "ordered",
#'   gets an extra colour, so that only missing values are ever grey.
#'
#' @param values six colours, for character, date, factor, integer, logical,
#'   and numeric, in that order
#' @param types character vector of the types in the data, can contain NA
#' @param labels legend labels or labeller function passed to
#'   `ggplot2::scale_fill_manual()` (default `ggplot2::waiver()`)
#'
#' @return a ggplot2 fill scale
#' @keywords internal
#' @noRd
vis_dat_scale_fill_manual <- function(
  values,
  types,
  labels = ggplot2::waiver()
) {
  names(values) <- c(
    "character",
    "date",
    "factor",
    "integer",
    "logical",
    "numeric"
  )
  # `vis_dat()` uses class names, `vis_guess()` uses readr's names
  values[c("Date", "double")] <- values[c("date", "numeric")]

  other_types <- types |> setdiff(c(names(values), NA)) |> sort()
  n_other_types <- length(other_types)

  # pink, purple, brown: distinct from both palettes and from grey
  extra_colours <- c("#c51b7d", "#40004b", "#543005")
  needs_more_colours <- n_other_types > length(extra_colours)
  if (needs_more_colours) {
    blend_colours <- scales::gradient_n_pal(extra_colours)
    extra_colours <- seq(0, 1, length.out = n_other_types) |> blend_colours()
  }
  values[other_types] <- extra_colours[seq_along(other_types)]

  # with zero rows, ggplot2 warns that no names match the data
  data_has_no_rows <- length(types) == 0
  if (data_has_no_rows) {
    values <- unname(values)
  }

  ggplot2::scale_fill_manual(
    values = values,
    na.value = "grey",
    labels = labels
  )
}

#' (Internal) Add a specific palette to a visdat plot
#'
#' @param vis_plot visdat plot created using `vis_gather_`, `vis_extract_value`
#'   and `vis_create_`
#' @param palette character "default", "qual" or "cb_safe". "default" (the
#'   default) provides the stock ggplot scale for separating the colours. "qual"
#'   uses an experimental qualitative colour scheme for providing distinct
#'   colours for each Type. "cb_safe" is a set of colours that are appropriate
#'   for those with colourblindness. "qual" and "cb_safe" are drawn from
#'   http://colorbrewer2.org/.
#' @param labels legend labels or labeller function passed to the fill scale
#'   (default `ggplot2::waiver()`). When `palette == "default"` and `labels` is
#'   not a `waiver`, `ggplot2::scale_fill_discrete(labels = labels)` is added.
#'
#' @return a visdat plot with a particular palette
#' @keywords internal
#' @noRd
#' @examples
#' \dontrun{
#' # see internal use inside vis_guess and vis_dat
#' }
#'
add_vis_dat_pal <- function(vis_plot, palette, labels = ggplot2::waiver()) {
  # palette options: http://docs.ggplot2.org/current/discrete_scale.html
  # qualitative, 6 colours --------------------------------------------------
  vis_pal_qual <- c(
    "#e41a1c", # red
    "#ffff33", # yellow
    "#ff7f00", # Orange
    "#377eb8", # blue
    "#4daf4a", # Green
    "#984ea3"
  ) # Purple

  # diverging, 6 colours, colour-blind safe -------------------------------
  vis_pal_cb_safe <- c(
    '#d73027', # red
    '#fc8d59', # orange
    '#fee090', # yellow
    '#e0f3f8', # light blue
    '#91bfdb', # mid blue
    '#4575b4'
  ) # dark blue

  if (palette == "default") {
    if (inherits(labels, "waiver")) {
      vis_plot
    } else {
      vis_plot + ggplot2::scale_fill_discrete(labels = labels)
    }
  } else if (palette == "qual") {
    vis_plot +
      vis_dat_scale_fill_manual(
        vis_pal_qual,
        types = vis_plot$data$valueType,
        labels = labels
      )
  } else if (palette == "cb_safe") {
    vis_plot +
      vis_dat_scale_fill_manual(
        vis_pal_cb_safe,
        types = vis_plot$data$valueType,
        labels = labels
      )
  } else {
    cli::cli_abort(
      c(
        "Palette arguments need to be one of: 'qual', 'cb_safe', or 'default'",
        "You palette argument was: {.arg {palette}}"
      )
    )
  } # close else brace
} # close the function

#' Create labels for the columns containing the percent missing data
#'
#' @param x data.frame
#' @param col_order_index the order of the columns
#' @note internal
#' @keywords internal
#' @noRd
#' @return data.frame containing the missingness percent down to 0.1 percent
#'
label_col_missing_pct <- function(x, col_order_index) {
  # present everything in the right order

  labelled_pcts <- colMeans(is.na(x))[col_order_index] |>
    purrr::map_chr(function(x) {
      dplyr::case_when(
        x == 0 ~ "0%",
        x < 0.001 ~ "<0.1%",
        x < 0.01 ~ "<1%",
        x >= 0.01 ~ scales::percent(x, accuracy = 1)
      )
    })

  glue::glue("{col_order_index} ({labelled_pcts})")
}


#' Label the legend with the percent of missing data
#'
#' `miss_guide_label` is an internal function for vis_miss to label the legend.
#'
#' @param x is a dataframe passed from vis_miss(x).
#'
#' @return a tibble with two columns `p_miss_lab` and `p_pres_lab`,
#'   containing the labels to use for present and missing. A dataframe is
#'   returned because I think it is a good style habit compared to a list.
#' @noRd
#' @keywords internal
#'
miss_guide_label <- function(x) {
  p_miss <- (mean(is.na(x)) * 100)

  if (p_miss == 0) {
    p_miss_lab <- "No Missing Values"

    p_pres_lab <- "Present (100%)"
  } else if (p_miss < 0.1) {
    p_miss_lab <- "Missing (< 0.1%)"

    p_pres_lab <- "Present (> 99.9%)"
  } else {
    # calculate rounded percentages
    p_miss <- round(p_miss, 1)
    p_pres <- 100 - p_miss

    # create the labels
    p_miss_lab <- glue::glue("Missing \n({p_miss}%)")

    p_pres_lab <- glue::glue("Present \n({p_pres}%)")
  }

  label_frame <- tibble::tibble(p_miss_lab, p_pres_lab)

  return(label_frame)
}


#' Label the legend with the percent of each class
#'
#' `dat_guide_label` is an internal function for `vis_dat` to build legend
#'   labels showing the percentage of each class in the data.
#'
#' @param value_types character vector of cell types (may contain `NA`).
#'
#' @return a labeller function suitable for the `labels` argument of a
#'   discrete ggplot2 fill scale, or `ggplot2::waiver()` when empty.
#' @noRd
#' @keywords internal
#'
dat_guide_label <- function(value_types) {
  total <- length(value_types)
  if (total == 0) {
    return(ggplot2::waiver())
  }

  unique_types <- unique(value_types)
  counts <- tabulate(match(value_types, unique_types))

  function(breaks) {
    if (length(breaks) == 0) {
      return(character(0))
    }
    idx <- match(breaks, unique_types)
    pcts <- (counts[idx] / total) * 100
    pct_labels <- dplyr::case_when(
      is.na(pcts) ~ NA_character_,
      pcts == 100 ~ "100%",
      pcts < 0.1 ~ "< 0.1%",
      pcts > 99.9 ~ "> 99.9%",
      .default = paste0(round(pcts, 1), "%")
    )
    break_names <- ifelse(is.na(breaks), "NA", breaks)
    ifelse(
      is.na(pct_labels),
      break_names,
      as.character(glue::glue("{break_names} ({pct_labels})"))
    )
  }
}


#' (Internal) Are they all numeric columns?
#'
#' @param x data.frame
#' @param ... optional extra inputs
#'
#' @return logical - TRUE means that there is a column with numerics, FALSE
#'   means there is a column that is not numeric
#' @noRd
#' @keywords internal
#'
#' @examples
#'
#'\dontrun{
#' all_numeric(airquality) # TRUE
#' all_numeric(iris) # FALSE
#'}
#'
all_numeric <- function(x, ...) {
  all(as.logical(lapply(x, is.numeric)))
}
# Can I capture moving from a value to NA, or, from NA to another value?

is_binary <- function(x) all(x %in% c(0L, 1L, NA))

all_binary <- function(x, ...) {
  all(as.logical(lapply(x, is_binary)))
}

#' Test if input is a data.frame
#'
#' @param x object
#'
#' @return an error if input (x) is not a data.frame
#'
#' @examples
#' \dontrun{
#' # success
#' test_if_dataframe(airquality)
#' #fail
#' test_if_dataframe(AirPassengers)
#' }
#' @keywords internal
#' @noRd
test_if_dataframe <- function(x) {
  if (!inherits(x, "data.frame")) {
    cli::cli_abort(
      c(
        "{.code vis_dat()} requires a {.cls data.frame}",
        "the object I see has class(es): ",
        "{.cls {glue::glue_collapse(class(x), sep = ', ', last = ', and ')}}"
      )
    )
  }
}

test_if_all_numeric <- function(data) {
  if (!all_numeric(data)) {
    cli::cli_abort(
      c(
        "Data input can only contain numeric values",
        "Please subset the data to the numeric values you would like.",
        "{.code dplyr::select(<data>, where(is.numeric))}",
        "Can be helpful here!"
      )
    )
  }
}

test_if_all_binary <- function(data) {
  if (!all_binary(data)) {
    cli::cli_abort(
      c(
        "data input can only contain binary values",
        "This means values are either 0 or 1, or NA.",
        "Please subset the data to be binary values, or see {.code ?vis_value.}"
      )
    )
  }
}

monotonic <- function(x) all(diff(x) == 0)

#' Scale a vector between 0 and one.
#'
#' @param x numeric vector
#'
#' @return numeric vector between 0 and 1
#' @noRd
#' @keywords internal
scale_01 <- function(x) {
  if (monotonic(x)) {
    return((x / x))
  }
  (x - min(x, na.rm = TRUE)) / diff(range(x, na.rm = TRUE))
}

group_by_fun <- function(data, .fun, ...) {
  tidyr::nest(data) |>
    dplyr::mutate(data = purrr::map(data, .fun, ...)) |>
    tidyr::unnest(cols = c(data))
}

data_vis_class_not_implemented <- function(fun) {
  cli::cli_abort(
    c(
      "We have not (yet) implemented the method for {.code fun} for \\
      object with class(es): ",
      "{.cls {glue::glue_collapse(class(x), sep = ', ', last = ', and ')}}"
    )
  )
}

update_col_order_index <- function(
  col_order_index,
  facet,
  env = environment()
) {
  group_string <- deparse(substitute(facet, env = env))

  facet_position <- which(col_order_index == group_string)
  col_order_index <- col_order_index[-facet_position]
}

test_if_large_data <- function(x, large_data_size, warn_large_data) {
  if (ncol(x) * nrow(x) > large_data_size && warn_large_data) {
    cli::cli_abort(
      c(
        "Data exceeds recommended size for visualisation",
        "Consider downsampling your data with {.fn dplyr::slice_sample}",
        "Or set argument, {.arg warn_large_data} = {.arg FALSE}"
      )
    )
  }
}

fast_n_miss_col <- function(x) colSums(is.na(x))

n_miss_col <- function(data, sort = FALSE) {
  # if no list columns
  any_list <- any(purrr::map_lgl(data, is.list))
  if (!any_list) {
    n_missing_cols <- fast_n_miss_col(data)
  } else if (any_list) {
    n_missing_cols <- fast_n_miss_col(fingerprint_df(data))
  }

  if (sort) {
    n_missing_cols <- sort(n_missing_cols, decreasing = TRUE)
  }

  n_missing_cols
}

test_if_dims_identical <- function(
  x,
  y,
  arg_x = rlang::caller_arg(x),
  arg_y = rlang::caller_arg(y),
  call = rlang::caller_env()
) {
  if (!identical(dim(x), dim(y))) {
    cli::cli_abort(
      message = c(
        "{.fun vis_compare} requires identical dimensions of {.arg {arg_x}} \\
        and {.arg {arg_y}}",
        "The dimensions of {.arg {arg_x}} are: {dim(x)}",
        "The dimensions of {.arg {arg_y}} are: {dim(y)}"
      ),
      call = call
    )
  }
}
