library(dplyr)
# try out all the options
vis_dat_plot <- vis_dat(typical_data)
vis_dat_plot_sort_type <- vis_dat(typical_data, sort_type = FALSE)
vis_dat_plot_pal_qual <- vis_dat(typical_data, palette = "qual")
vis_dat_plot_pal_cb <- vis_dat(typical_data, palette = "cb_safe")

test_that("vis_dat creates the right plot", {
  skip_on_cran()
  skip_on_ci()
  vdiffr::expect_doppelganger("vis_dat vanilla", vis_dat_plot)
  vdiffr::expect_doppelganger("vis_dat sort_type", vis_dat_plot_sort_type)
  vdiffr::expect_doppelganger(
    "vis_dat qualitative palette",
    vis_dat_plot_pal_qual
  )
  vdiffr::expect_doppelganger(
    "vis_dat colourblind safe palette",
    vis_dat_plot_pal_cb
  )
})

test_that("vis_dat doesn't fail when using diamonds", {
  expect_s3_class(vis_dat(ggplot2::diamonds), "gg")
})

test_that("vis_dat palettes only show missing values in grey (#55)", {
  skip_on_cran()
  skip_on_ci()
  # the last four types have no fixed colour, one more than the extra colours
  no_missing <- tibble::tibble(
    number = 1.5,
    date = as.Date("2024-01-01"),
    datetime = as.POSIXct("2024-01-01", tz = "UTC"),
    duration = as.difftime(1, units = "mins"),
    list = list(1),
    ordered = factor("a", ordered = TRUE)
  )

  vdiffr::expect_doppelganger(
    "vis_dat qual no missing",
    vis_dat(no_missing, palette = "qual")
  )
  vdiffr::expect_doppelganger(
    "vis_dat cb safe no missing",
    vis_dat(no_missing, palette = "cb_safe")
  )
})

test_that("vis_dat palettes don't give a warning for zero rows", {
  no_rows <- iris[0, ]
  no_rows |>
    vis_dat() |>
    ggplot2::ggplot_build() |>
    expect_no_warning()
  no_rows |>
    vis_dat(palette = "qual") |>
    ggplot2::ggplot_build() |>
    expect_no_warning()
  no_rows |>
    vis_dat(palette = "cb_safe") |>
    ggplot2::ggplot_build() |>
    expect_no_warning()
})

test_that("vis_dat shows class percentages in legend by default (#29)", {
  expected_labs <- c(
    "character (21.1%)",
    "factor (31.1%)",
    "logical (22.2%)",
    "numeric (21.1%)",
    "NA (4.4%)"
  )
  for (pal in c("default", "qual", "cb_safe")) {
    guide_with_perc <- ggplot2::get_guide_data(
      vis_dat(typical_data, palette = pal),
      "fill"
    )
    expect_identical(guide_with_perc$.label, expected_labs)

    guide_no_perc <- ggplot2::get_guide_data(
      vis_dat(typical_data, palette = pal, show_perc = FALSE),
      "fill"
    )
    expect_identical(
      guide_no_perc$.label,
      c("character", "factor", "logical", "numeric", NA_character_)
    )
  }
})

test_that("vis_dat formats edge-case legend percentages (#29)", {
  tiny_na <- data.frame(a = c(1:10000, NA))
  expect_identical(
    ggplot2::get_guide_data(vis_dat(tiny_na), "fill")$.label,
    c("integer (> 99.9%)", "NA (< 0.1%)")
  )

  all_int <- data.frame(a = 1:5)
  expect_identical(
    ggplot2::get_guide_data(vis_dat(all_int), "fill")$.label,
    "integer (100%)"
  )

  all_na <- data.frame(a = c(NA, NA))
  expect_identical(
    ggplot2::get_guide_data(vis_dat(all_na), "fill")$.label,
    "NA (100%)"
  )

  expect_identical(
    ggplot2::get_guide_data(vis_dat(airquality, facet = Month), "fill")$.label,
    c("integer (74.2%)", "numeric (20%)", "NA (5.8%)")
  )
})

test_that("vis_dat fails when the wrong palette is provided", {
  expect_snapshot(
    error = TRUE,
    vis_dat(typical_data, palette = "wat")
  )
})

test_that("vis_dat fails when an object of the wrong class is provided", {
  expect_snapshot(
    error = TRUE,
    vis_dat(AirPassengers)
  )
})

vis_dat_facet <- vis_dat(airquality, facet = Month)

test_that("vis_dat works with facetting", {
  skip_on_ci()
  skip_on_cran()
  vdiffr::expect_doppelganger("vis_dat_facet", vis_dat_facet)
})

the_vis_dat_data <- data_vis_dat(airquality)
the_vis_dat_data_month <- airquality |> group_by(Month) |> data_vis_dat()

test_that("data_vis_dat gets the data properly", {
  expect_type(the_vis_dat_data, "list")
  expect_s3_class(the_vis_dat_data, "data.frame")
  expect_snapshot(the_vis_dat_data)
})

test_that("data_vis_dat gets the data properly for groups", {
  expect_type(the_vis_dat_data_month, "list")
  expect_s3_class(the_vis_dat_data_month, "data.frame")
  expect_snapshot(the_vis_dat_data_month)
})
