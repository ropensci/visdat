vis_binary_plot <- vis_binary(dat_bin)

test_that("vis_binary creates the right plot", {
  skip_on_cran()
  skip_on_ci()
  vdiffr::expect_doppelganger("vis_binary vanilla", vis_binary_plot)
})

test_that("vis_binary sends an error when used with the wrong data", {
  expect_snapshot(
    error = TRUE,
    vis_binary(iris)
  )
})

test_that("vis_binary uses the same colour for a value in any order", {
  one_first <- data.frame(x = c(1, 0, NA))
  vdiffr::expect_doppelganger("vis_binary one first", vis_binary(one_first))

  only_ones <- data.frame(x = c(1, 1))
  vdiffr::expect_doppelganger("vis_binary only ones", vis_binary(only_ones))

  true_first <- data.frame(x = c(TRUE, FALSE))
  vdiffr::expect_doppelganger("vis_binary true first", vis_binary(true_first))
})

test_that("vis_binary doesn't give a warning for zero rows", {
  dat_bin[0, ] |>
    vis_binary() |>
    ggplot2::ggplot_build() |>
    expect_no_warning()
})
