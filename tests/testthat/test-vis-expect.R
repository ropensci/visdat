dat_test <- tibble::tribble(
  ~x , ~y  ,
  -1 , "A" ,
   0 , "B" ,
   1 , "C" ,
  NA , NA
)


# try out all the options
vis_expect_plot <- vis_expect(dat_test, \(x) x == -1)
vis_expect_plot_show_perc_true <- vis_expect(
  dat_test,
  \(x) x == -1,
  show_perc = FALSE
)

test_that("vis_expect creates the right plot", {
  skip_on_cran()
  skip_on_ci()
  vdiffr::expect_doppelganger("vis_expect vanilla", vis_expect_plot)
  vdiffr::expect_doppelganger(
    "vis_expect show perc true",
    vis_expect_plot_show_perc_true
  )
})

test_that("vis_expect legend has TRUE and FALSE when only one occurs (#123)", {
  x <- data.frame(x = c(1, 2, NA))
  all_true <- vis_expect(x, \(x) x > 0)
  vdiffr::expect_doppelganger("vis_expect all true", all_true)

  all_false <- vis_expect(x, \(x) x < 0)
  vdiffr::expect_doppelganger("vis_expect all false", all_false)
})

test_that("vis_expect treats results of 0 and 1 as FALSE and TRUE", {
  expect_equal(
    vis_expect(dat_test, \(x) as.numeric(x == -1))$data,
    vis_expect_plot$data
  )
})

test_that("vis_expect fails when an object of the wrong class is provided", {
  expect_snapshot(
    error = TRUE,
    vis_expect(AirPassengers, \(x) x < 20)
  )
})
