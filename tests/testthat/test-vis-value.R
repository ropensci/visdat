vis_value_plot <- vis_value(airquality)

test_that("vis_value creates the right plot", {
  skip_on_cran()
  skip_on_ci()
  vdiffr::expect_doppelganger("vis_value vanilla", vis_value_plot)
})

test_that("vis_value sends an error when used with the wrong data", {
  expect_snapshot_error(
    vis_value(iris)
  )
})

dat <- data.frame(
  constant = 34,
  regular = 1:5,
  sub_regular = c(NA, NA, 1, 2, 34)
)

vis_value_constant <- vis_value(dat, na_colour = "red")

test_that("vis_value works when there is data of constant value", {
  skip_on_cran()
  skip_on_ci()
  vdiffr::expect_doppelganger("vis_value constant", vis_value_constant)
})

test_that("vis_value works when missing values split a constant column", {
  constant <- data.frame(split = c(5, NA, 5), zero = 0, missing = NA_real_)
  vdiffr::expect_doppelganger(
    "vis_value constant with missings",
    vis_value(constant, na_colour = "red")
  )
})

test_that("scale_01 returns 1 for a constant and keeps missing values", {
  expect_equal(scale_01(c(5, NA, 5)), c(1, NA, 1))
  expect_equal(scale_01(c(0, 0)), c(1, 1))
  expect_equal(scale_01(c(NA_real_, NA)), c(NA_real_, NA))
  # not constant, but no two adjacent values differ
  expect_equal(scale_01(c(1, NA, 3, NA, 2)), c(0, NA, 1, NA, 0.5))
})
