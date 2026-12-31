root <- here::here()

test_that("nichols_modesto_2024 N2O rows keep the published emitter values", {
  obs_path <- file.path(root, "data", "observations.csv")
  skip_if_not(file.exists(obs_path), "observations not generated yet")
  derived <- readr::read_csv(
    file.path(root, "data_raw", "nichols_modesto_2024", "n2o_flux_chamber_weighting.csv"),
    col_types = readr::cols(
      date = readr::col_character(), treatment_id = readr::col_character(),
      replicate_id = readr::col_character(), highest_chamber_cm = readr::col_integer(),
      units = readr::col_character(), .default = readr::col_double()
    ),
    show_col_types = FALSE
  )
  obs <- readr::read_csv(obs_path,
    col_types = readr::cols(.default = readr::col_character()),
    na = character(), show_col_types = FALSE
  )
  obs <- obs[obs$dataset_id == "nichols_modesto_2024" & obs$variable == "N2O_flux", ]
  key <- function(date, treatment_id, replicate_id) paste(date, treatment_id, replicate_id)

  expect_equal(nrow(derived), 54L)
  expect_equal(nrow(obs), 54L)
  expect_false(anyDuplicated(key(obs$min_date, obs$treatment_id, obs$replicate_id)) > 0)
  obs <- obs[match(
    key(derived$date, derived$treatment_id, derived$replicate_id),
    key(obs$min_date, obs$treatment_id, obs$replicate_id)
  ), ]
  expect_false(anyNA(obs$value))
  # the curated rows are the archive's emitter values, so replacing them with a
  # derived estimate in the workbook, or regenerating one without the other, fails
  expect_equal(as.numeric(obs$value), round(derived$published_emitter, 2))
  expect_identical(obs$reported_units, derived$units)
  expect_true(all(obs$fill_status == "FILLED_DATASET"))

  chambers <- with(derived, cbind(chamber_0cm, chamber_50cm, chamber_150cm))
  # the archived emitter value is one fifth of the highest chamber
  expect_equal(derived$published_emitter, apply(chambers, 1, max) / 5)
  expect_identical(
    derived$highest_chamber_cm,
    c(0L, 50L, 150L)[max.col(chambers, ties.method = "first")]
  )
  # trapezoids across the row, flux held constant beyond 150 cm
  trapezoid <- function(width) {
    (0.25 * chambers[, 1] + 0.75 * chambers[, 2] + (width - 1) * chambers[, 3]) / width
  }
  # the CSV rounds to 4 decimals
  off <- function(x, y) max(abs(x - y))
  expect_lt(off(derived$derived_equal, rowMeans(chambers)), 1e-4)
  expect_lt(off(derived$derived_transect_1p5m, trapezoid(1.5)), 1e-4)
  expect_lt(off(derived$derived_strip_2m, trapezoid(2)), 1e-4)
  expect_lt(off(derived$derived_orchard_3p2m, trapezoid(3.2)), 1e-4)
})
