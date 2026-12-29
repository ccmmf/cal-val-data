#!/usr/bin/env Rscript

# relate the archived chamber N2O fluxes (QdripZone.csv) to the emitter fluxes
# curated as N2O_flux (Qdripemitter.csv), and compute area-weighted
# alternatives by trapezoidal integration across the row; see
# data_entry_report.md
#
#   Rscript weight_chamber_n2o.R [archive_dir]
#
# archive_dir holds QdripZone.csv and Qdripemitter.csv as downloaded from the
# USDA Ag Data Commons record; a file missing from it is downloaded there, and
# without it both are downloaded to a temporary directory. Either way they are
# checked against pinned md5 sums before they are read.

library(dplyr)
library(readr)
library(tidyr)

# Options -----------------------------------------------------------------

output_file <- "n2o_flux_chamber_weighting.csv"
observations_file <- file.path("..", "..", "data", "observations.csv")
units <- "g N2O-N ha-1 day-1"

# pinned by md5 so a silently replaced download fails instead of shifting values
sources <- list(
  chambers = list(
    file = "QdripZone.csv",
    url = "https://ndownloader.figshare.com/files/47518430",
    md5 = "74567475f426b4bcfa59c76d221eaf70"
  ),
  emitter = list(
    file = "Qdripemitter.csv",
    url = "https://ndownloader.figshare.com/files/47518427",
    md5 = "af61c375c29720b1d51ce8203f709667"
  )
)

# the archive's 2019 season is the 9 curated dates, 2018-12-17 to 2019-08-07
season <- 2019L

# block 2 is No Compost and block 2C is Compost; `treat` labels the No Compost
# chambers FJ-BL rather than Drip on two dates, so treatment follows block
treatments <- tibble(
  block = c("2", "2C"),
  treatment_id = c("no_compost", "compost"),
  treat = list(c("Drip", "FJ-BL"), "Drip (2C)")
)

# chamber distance from the emitter, across the row, in m
positions_m <- c(0, 0.5, 1.5)

# half widths of the orchard floor integrated over, from the emitter line;
# rows are 6.4 m apart, so 3.2 m reaches the alley midpoint
widths_m <- c(transect_1p5m = 1.5, strip_2m = 2, orchard_3p2m = 3.2)

# Read sources ------------------------------------------------------------

args <- commandArgs(trailingOnly = TRUE)
archive_dir <- if (length(args)) args[1] else tempfile("nichols-")

locate <- function(src) {
  path <- file.path(archive_dir, src$file)
  if (!file.exists(path)) {
    dir.create(archive_dir, showWarnings = FALSE)
    download.file(src$url, path, mode = "wb", quiet = TRUE)
  }
  md5 <- unname(tools::md5sum(path))
  if (md5 != src$md5) {
    stop("md5 mismatch for ", path, ": expected ", src$md5, ", got ", md5,
      call. = FALSE
    )
  }
  path
}
paths <- lapply(sources, locate)

# fluxes are mg N2O-N ha-1 day-1 in the archive; /1000 gives the curated units.
# in 2019 every chamber value is a whole number of mg and every emitter value a
# multiple of 0.1 mg, so 4 decimals in g is exact
chambers <- read_csv(paths$chambers,
  col_types = cols_only(
    Date = col_date(), treat = col_character(), block = col_character(),
    rep = col_integer(), dist = col_integer(), Season = col_integer(),
    n2oslope = col_double(), n2oN_rect_mg_ha_day = col_double()
  ),
  name_repair = "unique_quiet", progress = FALSE
) |>
  filter(Season == season)

emitter <- read_csv(paths$emitter,
  col_types = cols_only(
    Date = col_date(), block = col_character(), rep = col_integer(),
    Season = col_integer(), n2oN_emitter_mg_ha_day = col_double()
  ),
  name_repair = "unique_quiet", progress = FALSE
) |>
  filter(Season == season)

labels <- chambers |>
  distinct(block, treat) |>
  inner_join(treatments, by = "block") |>
  filter(!mapply(`%in%`, treat.x, treat.y))
stopifnot(
  nrow(chambers) == 162,
  nrow(emitter) == 54,
  setequal(chambers$block, treatments$block),
  nrow(labels) == 0,
  identical(sort(unique(chambers$dist)), as.integer(100 * positions_m)),
  !anyNA(chambers$n2oN_rect_mg_ha_day),
  !anyNA(emitter$n2oN_emitter_mg_ha_day)
)

# the archive floors a chamber flux at 0 where its N2O slope is negative
clipped <- chambers$n2oN_rect_mg_ha_day == 0
stopifnot(
  all(chambers$n2oN_rect_mg_ha_day >= 0),
  identical(clipped, chambers$n2oslope < 0)
)

# Weightings --------------------------------------------------------------

# trapezoidal integration from the emitter to `width`: linear between chambers,
# each interval split equally between its two chambers, and the outermost
# chamber's flux held constant beyond it. Symmetric across the row, so one side
# stands for both. Returns the share of `width` each chamber represents
trapezoid_weights <- function(width, x = positions_m) {
  stopifnot(width >= max(x))
  gaps <- diff(x)
  w <- c(gaps / 2, 0) + c(0, gaps / 2)
  w[length(w)] <- w[length(w)] + width - max(x)
  w / width
}

# rows are weightings, columns the 0, 50 and 150 cm chambers
weights <- rbind(equal = rep(1 / 3, 3), t(sapply(widths_m, trapezoid_weights)))
colnames(weights) <- c("w0", "w50", "w150")
stopifnot(
  all(abs(rowSums(weights) - 1) < 1e-12),
  # the 3.2 m case: 0.25, 0.75 and 2.20 m of 3.2 m
  all(abs(weights["orchard_3p2m", ] - c(0.25, 0.75, 2.2) / 3.2) < 1e-12)
)

apply_weights <- function(name, F0, F50, F150) {
  w <- weights[name, ]
  w[["w0"]] * F0 + w[["w50"]] * F50 + w[["w150"]] * F150
}

# Join chambers to the emitter values -------------------------------------

flux <- chambers |>
  transmute(
    date = Date, block, replicate_id = rep,
    position = paste0("chamber_", dist, "cm"),
    value = n2oN_rect_mg_ha_day / 1000
  ) |>
  pivot_wider(names_from = position, values_from = value) |>
  inner_join(
    transmute(emitter,
      date = Date, block, replicate_id = rep,
      published_emitter = n2oN_emitter_mg_ha_day / 1000
    ),
    by = c("date", "block", "replicate_id"),
    relationship = "one-to-one"
  ) |>
  inner_join(select(treatments, block, treatment_id), by = "block") |>
  mutate(
    chamber_max = pmax(chamber_0cm, chamber_50cm, chamber_150cm),
    highest_chamber_cm = c(0L, 50L, 150L)[max.col(
      cbind(chamber_0cm, chamber_50cm, chamber_150cm),
      ties.method = "first"
    )],
    derived_equal = apply_weights("equal", chamber_0cm, chamber_50cm, chamber_150cm),
    derived_transect_1p5m = apply_weights("transect_1p5m", chamber_0cm, chamber_50cm, chamber_150cm),
    derived_strip_2m = apply_weights("strip_2m", chamber_0cm, chamber_50cm, chamber_150cm),
    derived_orchard_3p2m = apply_weights("orchard_3p2m", chamber_0cm, chamber_50cm, chamber_150cm)
  )

ties <- with(flux, (chamber_0cm == chamber_max) + (chamber_50cm == chamber_max) +
  (chamber_150cm == chamber_max))
stopifnot(
  nrow(flux) == 54,
  nrow(distinct(flux, date, treatment_id, replicate_id)) == 54,
  !anyNA(flux),
  all(ties == 1),
  # the archived emitter value is one fifth of the highest chamber
  all(abs(flux$published_emitter - flux$chamber_max / 5) < 1e-9)
)

# How the emitter value relates to the chambers ---------------------------

message(sprintf(
  "published emitter value = highest chamber / 5 in %d of %d cases",
  nrow(flux), nrow(flux)
))
message(sprintf(
  "highest chamber at 0 cm in %d, 50 cm in %d, 150 cm in %d",
  sum(flux$highest_chamber_cm == 0), sum(flux$highest_chamber_cm == 50),
  sum(flux$highest_chamber_cm == 150)
))
message(sprintf(
  "published below the three-chamber mean in %d, below the lowest chamber in %d",
  sum(flux$published_emitter < flux$derived_equal),
  sum(flux$published_emitter < pmin(flux$chamber_0cm, flux$chamber_50cm, flux$chamber_150cm))
))
message(sprintf(
  "chamber fluxes floored at 0 (negative slope): %d of %d",
  sum(clipped), length(clipped)
))

# Treatment means under each weighting ------------------------------------

estimates <- c(
  "chamber_0cm", "chamber_50cm", "chamber_150cm",
  "published_emitter", "derived_equal", "derived_transect_1p5m",
  "derived_strip_2m", "derived_orchard_3p2m"
)
summary <- flux |>
  group_by(treatment_id) |>
  summarise(n = n(), across(all_of(estimates), mean), .groups = "drop") |>
  pivot_longer(all_of(estimates), names_to = "estimate") |>
  pivot_wider(names_from = treatment_id, values_from = value) |>
  mutate(reduction_pct = 100 * (1 - compost / no_compost))
stopifnot(all(summary$n == 27))

message("\nweights (share of the half width each chamber represents):")
print(cbind(width_m = c(equal = NA, widths_m), weights), digits = 4)
message("\ntreatment means, ", units, ", over 9 dates x 3 replicates:")
print(as.data.frame(select(summary, -n)), digits = 3, row.names = FALSE)

# Curated values are the published ones -----------------------------------

# the curated N2O_flux rows are the archive's emitter values to 2 decimals;
# none of the derived estimates are in data/
if (file.exists(observations_file)) {
  curated <- read_csv(observations_file,
    col_types = cols(.default = col_character()), progress = FALSE
  ) |>
    filter(dataset_id == "nichols_modesto_2024", variable == "N2O_flux") |>
    transmute(
      date = as.Date(min_date), treatment_id,
      replicate_id = as.integer(replicate_id), value = as.numeric(value),
      reported_units
    ) |>
    inner_join(flux, by = c("date", "treatment_id", "replicate_id"),
      relationship = "one-to-one"
    )
  stopifnot(
    nrow(curated) == 54,
    all(curated$reported_units == units),
    all(abs(curated$value - round(curated$published_emitter, 2)) < 1e-9)
  )
  message("\ndata/observations.csv holds the published emitter values (54 rows, 2 decimals)")
}

# Write -------------------------------------------------------------------

result <- flux |>
  transmute(
    date, treatment_id, replicate_id,
    chamber_0cm, chamber_50cm, chamber_150cm, highest_chamber_cm,
    published_emitter, derived_equal, derived_transect_1p5m,
    derived_strip_2m, derived_orchard_3p2m,
    units = units
  ) |>
  mutate(across(
    c(starts_with("chamber_"), published_emitter, starts_with("derived_")),
    \(x) round(x, 4)
  )) |>
  arrange(date, treatment_id, replicate_id)

write_csv(result, output_file)
message("wrote ", nrow(result), " rows to ", output_file)
