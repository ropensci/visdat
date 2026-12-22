library(dplyr)
# try out all the options
vis_miss_plot <- vis_miss(typical_data)
vis_miss_plot_cluster <- vis_miss(typical_data, cluster = TRUE)
vis_miss_plot_sort_rows <- vis_miss(typical_data, sort_miss = TRUE)
vis_miss_plot_show_perc <- vis_miss(typical_data, show_perc = FALSE)
vis_miss_plot_show_perc_col <- vis_miss(typical_data, show_perc_col = FALSE)
vis_miss_plot_show_perc_col_t <- vis_miss(typical_data, show_perc_col = TRUE)

test_that("vis_miss creates the right plot", {
  skip_on_cran()
  skip_on_ci()
  vdiffr::expect_doppelganger("vis_miss vanilla", vis_miss_plot)
  vdiffr::expect_doppelganger("vis_miss cluster", vis_miss_plot_cluster)
  vdiffr::expect_doppelganger("vis_miss sort rows", vis_miss_plot_sort_rows)
  vdiffr::expect_doppelganger("vis_miss show percent", vis_miss_plot_show_perc)
  vdiffr::expect_doppelganger(
    "vis_miss show percent in columns",
    vis_miss_plot_show_perc_col
  )
  vdiffr::expect_doppelganger(
    "vis_miss no show percent in columns",
    vis_miss_plot_show_perc_col_t
  )
})

test_that("vis_miss fails when an object of the wrong class is provided", {
  expect_snapshot(
    error = TRUE,
    vis_miss(AirPassengers)
  )
})

star_wars_missings <- starwars |>
  select(-name, -skin_color, -eye_color, -films)
vis_miss_list <- vis_miss(star_wars_missings)
vis_miss_list_sort_rows <- vis_miss(starwars, sort_miss = TRUE)

test_that("vis_miss manage missings in list columns", {
  skip_on_cran()
  skip_on_ci()
  vdiffr::expect_doppelganger("vis_miss list", vis_miss_list)
  vdiffr::expect_doppelganger(
    "vis_miss list sort rows",
    vis_miss_list_sort_rows
  )
})

test_that("vis_miss correctly see missings in columns labels", {
  x_labs <- tibble::tibble(x_lab = vis_miss_list$scales$scales[[3]]$labels)
  expect_snapshot(x_labs)
})

test_that("vis_miss correctly aggregate missings in legend", {
  legend_lab <- tibble::tibble(x_lab = vis_miss_list$scales$scales[[2]]$labels)
  expect_snapshot(legend_lab)
})

vis_miss_facet <- vis_miss(airquality, facet = Month)
vis_miss_facet_no_pct <- vis_miss(airquality, facet = Month, show_perc = FALSE)

test_that("vis_miss works with facets", {
  skip_on_cran()
  skip_on_ci()
  vdiffr::expect_doppelganger("vis_miss_facet", vis_miss_facet)
  vdiffr::expect_doppelganger("vis_miss_facet_no_pct", vis_miss_facet_no_pct)
})

the_vis_miss_data <- data_vis_miss(airquality)
the_vis_miss_data_month <- airquality |> group_by(Month) |> data_vis_miss()

test_that("data_vis_miss gets the data properly", {
  expect_type(the_vis_miss_data, "list")
  expect_s3_class(the_vis_miss_data, "data.frame")
  expect_snapshot(the_vis_miss_data)
})

test_that("data_vis_miss gets the data properly for groups", {
  expect_type(the_vis_miss_data_month, "list")
  expect_s3_class(the_vis_miss_data_month, "data.frame")
  expect_snapshot(the_vis_miss_data_month)
})

test_that("column percentage between 0.1% and 0.5% is reported as <1%", {
  x <- data.frame(
    miss_0 = rep(1, 10000),
    miss_0.08 = c(rep(NA_real_, 8), rep(1, 10000 - 8)),
    miss_0.2 = c(rep(NA_real_, 20), rep(1, 10000 - 20)),
    miss_0.8 = c(rep(NA_real_, 80), rep(1, 10000 - 80)),
    miss_3.4 = c(rep(NA_real_, 340), rep(1, 10000 - 340)),
    miss_23 = c(rep(NA_real_, 2300), rep(1, 10000 - 2300))
  )
  vis_miss_percentages <- vis_miss(x, sort_miss = TRUE)
  vdiffr::expect_doppelganger("vis_miss_percentages", vis_miss_percentages)
})

test_that("vis_miss uses missing colour and label when all values are NA", {
  all_na <- tibble::tibble(x = c(NA, NA, NA), y = c(NA, NA, NA))
  p_all_na <- vis_miss(all_na)
  built_all_na <- ggplot2::ggplot_build(p_all_na)
  guide_all_na <- ggplot2::get_guide_data(p_all_na, "fill")

  expect_equal(unique(built_all_na$data[[1]]$fill), "grey20")
  expect_equal(guide_all_na$fill, "grey20")
  expect_equal(as.character(guide_all_na$.label), "Missing \n(100%)")

  p_all_na_no_perc <- vis_miss(all_na, show_perc = FALSE)
  guide_no_perc <- ggplot2::get_guide_data(p_all_na_no_perc, "fill")
  expect_equal(guide_no_perc$fill, "grey20")
  expect_equal(as.character(guide_no_perc$.label), "Missing")

  all_pres <- tibble::tibble(x = c(1, 2, 3), y = c(4, 5, 6))
  p_all_pres <- vis_miss(all_pres)
  built_all_pres <- ggplot2::ggplot_build(p_all_pres)
  guide_all_pres <- ggplot2::get_guide_data(p_all_pres, "fill")

  expect_equal(unique(built_all_pres$data[[1]]$fill), "grey80")
  expect_equal(guide_all_pres$fill, "grey80")
  expect_equal(as.character(guide_all_pres$.label), "Present (100%)")
})
