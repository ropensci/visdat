# make a new dataset of iris that contains some NA values

iris_diff <- iris
iris_diff[1:10, 1:2] <- NA

vis_compare_plot <- vis_compare(iris, iris_diff)

test_that("vis_compare works", {
  skip_on_cran()
  skip_on_ci()
  vdiffr::expect_doppelganger("vis_compare vanilla", vis_compare_plot)
})

iris_add <- iris
iris_add$extra <- 1

test_that("vis_compare will not accept two dataframes of differing dims", {
  expect_snapshot(
    error = TRUE,
    vis_compare(iris, iris_add)
  )
})

test_that("vis_compare fails when an object of the wrong class is provided", {
  expect_snapshot(
    error = TRUE,
    vis_compare(iris, AirPassengers)
  )
  expect_snapshot(
    error = TRUE,
    vis_compare(AirPassengers, iris)
  )
  expect_snapshot(
    error = TRUE,
    vis_compare(AirPassengers, AirPassengers)
  )
})

test_that("vis_compare keeps the values of both data frames in their cells", {
  # columns are compared by position
  df1 <- data.frame(z = 1, a = 2)
  df2 <- data.frame(b = 3, y = 4)
  cells <- vis_compare(df1, df2)$data
  expect_equal(cells$variable, c("a", "z"))
  expect_equal(cells$value_df1, c("2", "1"))
  expect_equal(cells$value_df2, c("4", "3"))
})
