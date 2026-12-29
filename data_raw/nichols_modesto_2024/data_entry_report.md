# Data Entry Report — nichols_modesto_2024

**Dataset id:** `nichols_modesto_2024`
**Entered by:** Aritra Dey
**Entry date:** 2026-08-01

Provenance and curation record for the Nichols et al. (2024) almond
fertigation N₂O dataset (USDA-ARS, Modesto CA). Curated values live in the
workbook and export to `data/`; this report documents where the values
came from and the decisions made while curating them. Salinas and Modesto
share one curation workbook but are separate datasets — Salinas
(`white_salinas_2020`) is documented in its own report.

---

## Source

Values are pulled from the public archive; the companion journal article
supplies experimental design, methods, and cross-checks. Full citation
metadata is in `citations`.

- **Nichols et al. (2024)** — *Soil Science Society of America Journal*.
  Analysis paper: experimental design, chamber methodology, fertigation
  regime, and reported N₂O and soil results.
  <https://doi.org/10.1002/saj2.20615>
- **USDA Ag Data Commons** — archive of the underlying trial data (N₂O
  chamber measurements and single-timepoint soil data) from the same
  Modesto almond experiment.
  <https://doi.org/10.15482/USDA.ADC/26155504>

**License / attribution:** CC-BY (upstream). Attribute Nichols and the
USDA-ARS archive.

**Source preference:** where the archive reports at replicate (chamber
array) level, that resolution is ingested. Treatment-level summaries in the
analysis paper are used only to cross-check the archive ingest, never as a
substitute for it.

---

## Site and Experimental Design

- **Site:** USDA-ARS almond fertigation trial, Modesto, CA
  (`modesto_almond_usda`), 37.63, -121.09.
- **Period:** 2018–2019 (2 study years).
- **Design:** paired-treatment comparison, **`compost` vs `no_compost`** —
  an annual compost top-dress against a control, both on the **same
  high-frequency low-concentration drip fertigation**. N₂O measured with
  **3 replicate chamber arrays per treatment**; array is used as
  `replicate_id`. The `compost`/`no_compost` contrast is registered in
  `treatment_pairs` (`comparison_factor = compost`).
- **Crop:** established almond orchard (perennial), drip-fertigated.

---

## Variables Measured

Ingested to the `observations` tab in reported units:

| Variable | Units | Years | Notes |
|---|---|---|---|
| N₂O flux, `N2O_flux` | g N₂O-N ha⁻¹ day⁻¹ | 2018–2019 | closed static chamber, 9 dates (Dec 2018 – Aug 2019) |
| Total soil C, `soil_total_carbon_concentration` | % dry weight | 2019 | single timepoint (Aug 2019), 0–30 cm; a concentration, not a stock (see caveats) |
| Total soil N, `soil_total_nitrogen_concentration` | % dry weight | 2019 | single timepoint (Aug 2019) |
| Bulk density, `soil_bulk_density` | g cm⁻³ | 2019 | single timepoint (Aug 2019); sampling depth not reported, so `min_depth` / `max_depth` are NA (see caveats) |

Before [ccmmf/organization#302](https://github.com/ccmmf/organization/issues/302) these
were `N2O_flux_g_N_ha_d`, `total_C_pct`, `total_N_pct` and `bulk_density_g_cm3`.
`N2O_flux` now also holds the Bouldin chamber rows, which are N₂O mass rather than
N₂O-N and annual values rather than single dates, so select Modesto rows by
`dataset_id` (or `sitename`) and check `reported_units`.

N₂O is the trajectory variable (9 flux dates across a full season). The
soil variables (total C, total N, bulk density) are **single-timepoint**
(August 2019), so this dataset supports **N₂O treatment-contrast
validation with the spatial weighting stated, field-scale N₂O magnitudes
only under a stated spatial assumption, and no SOC trajectory** (see
"Limits for absolute N₂O validation").

---

## Methods

- **N₂O flux** by **closed static chamber** at 0, 50 and 150 cm from a
  drip emitter, sampled on **9 dates** (December 2018 to August 2019),
  **3 replicate arrays per treatment**. The curated values are the archive's
  emitter-level values; how they relate to the three chambers is under
  "What the distances from the emitter can support" below, and
  equal and area-weighted alternatives are under "Equal and area-weighted
  N₂O estimates".
- **Fertigation:** high-frequency, low-concentration drip, **≈195 kg N
  ha⁻¹ across ~14 events** over the season; recorded as fertilization
  events in `managements` with `level` / `units` where reported.
- **Compost:** annual top-dress on the `compost` treatment only, recorded
  as `event_type = compost_application` in `managements`.
- **Soil (total C, total N, bulk density):** single sampling in
  August 2019; method basis (dry combustion, mass vs volumetric) recorded
  on the `methods` rows.

---

## Dates

The N₂O archive reports **specific chamber sampling dates** (9 dates,
Dec 2018 – Aug 2019); those exact dates are carried in `min_date` /
`max_date` on the observation rows. Fertigation and compost events use the
dates the source reports where given, otherwise the source-stated window,
with the source phrase in `notes`. **Point dates are never invented.**

---

## Curation Decisions and Caveats

- **Single-timepoint soil.** Total C, total N, and bulk density are one
  sampling (Aug 2019). No pre-treatment or time-series soil, so this
  dataset cannot anchor a soil-C trajectory — it supports the N₂O
  compost-vs-control contrast, and field-scale N₂O magnitude only under a
  stated spatial assumption.
- **Soil carbon basis: concentration at fixed depth, not a stock.** The
  source reports **total C** by dry combustion on 0–30 cm cores (n = 3 per
  treatment; Table 1: 8.1 ± 2.9 mg g⁻¹ No Compost, 13.4 ± 2 Compost). No
  stock is published and none is curated. Total C includes any inorganic C,
  but soil pH is 6.16 (No Compost) and 6.68 (Compost), so carbonate should
  be negligible and total C is close to organic C here. Bulk density was
  measured separately in ~5.08 cm brass rings at each chamber distance from
  the emitter, and the authors note it "did not have a 1:1 correspondence
  with the depth of the soil samples". A stock built as total C ×
  bulk density × 30 cm is therefore a **fixed-depth** estimate with a depth
  mismatch, **not** an equivalent soil mass stock; any use of it should say
  so in the methods. It supports the compost-vs-control contrast at one
  date (0.81 vs 1.34 % total C in the curated rows), not change over time.
- **Limits for absolute N₂O validation.** The curated fluxes are the
  archive's emitter-level values, not a whole-orchard areal average and not
  an area-weighted combination of the three chambers (see "What the
  distances from the emitter can support"). Each is one fifth of the
  highest of three chambers that all sit within 1.5 m of the drip line, in
  rows 6.4 m apart. Weighting the same chambers equally or by area gives
  treatment means about two to three times larger (3.5 to 5.5 against 1.3
  to 2.2 g N₂O-N ha⁻¹ d⁻¹), and any field-scale weighting still
  extrapolates the 150 cm chamber over the unsampled alley ("Equal and
  area-weighted N₂O estimates"). Neither the published nor the derived
  values are measured field-scale fluxes, so a model's field-scale N₂O
  should not be compared with them in absolute terms without stating the
  spatial assumption. They remain usable for the compost-vs-control
  contrast if the weighting is stated, but the contrast is also sensitive
  to it: compost lowers N₂O by 10% to 43% depending on the weighting. The
  `methods` row and the row notes still describe an upscaling across the
  three collar zones; that text comes from the workbook and needs the same
  correction there.
- **Fluxes floored at zero.** The archive sets a chamber's flux to 0 where
  its N₂O concentration slope is negative: 10 of the 162 chamber values in
  the 2019 season are 0, each with a negative slope. The chamber values and
  the derived estimates built from them inherit this, so their low fluxes
  are biased slightly upward. The published and curated emitter values do
  not: the 10 zeros fall in 8 date × replicate cases, and in each of them
  the highest chamber is positive (at least 0.552 g N₂O-N ha⁻¹ d⁻¹), so one
  fifth of it does not depend on the floored chambers. The archive keeps
  the slopes; the negative fluxes they imply are not recovered here.
- **What the distances from the emitter can support.** Trees are 4.3 m apart
  along the row and rows 6.4 m apart, with a surface drip hose and an emitter
  every 3.7 m. The chambers sit 0, 50 and 150 cm from an emitter, across the
  row, and the paper scales N₂O to a 3.7 m × 2 m rectangle (7.4 m²) per
  emitter. Measured at each of the three positions: N₂O flux on every date;
  soil water content and temperature in the top 0–5 cm on most dates; NH₄⁺
  and NO₃⁻ in 0–30 cm cores taken from one replicate array per date (the
  archive repeats that value for all three replicates; values on 6 of 9
  dates for No Compost and 5 of 9 for Compost); and bulk density once, in
  brass rings about 5.08 cm tall (sampling depth not reported), curated as
  the six `zone_mean` bulk density rows. Of the by-position data, only bulk
  density is curated; N₂O is curated at emitter level. Total C and total N
  are 0–30 cm cores reported per treatment (n = 3), not by distance.
  The curated N₂O values (`N2O_flux`) are the archive's emitter
  values (`Qdripemitter.csv`; all 54 rows match). `QdripZone.csv` has all
  three chambers for all 54 date × replicate cases; on 2019-04-22 and
  2019-05-06 the No Compost chambers are labelled `FJ-BL` rather than
  `Drip`, but they are block 2 and give that day's emitter values. In every
  case the emitter value is the highest of the three chambers times the
  archive's `rectangle_area` of 198 cm² (a 50 cm × 3.96 cm rectangle per
  chamber, neither the 20 cm collar nor the paper's 7.4 m²), not a sum or
  area-weighted mean across positions. The highest chamber was at 0 cm in
  21 cases, 150 cm in 19 and 50 cm in 14. The archive then expresses the
  emitter value per 990 cm² and each chamber per 198 cm², so in g N per ha
  per day each curated value is exactly one fifth of the highest chamber's
  flux. It is therefore always below the three-chamber mean, and it is below
  the lowest chamber in 29 of the 54 cases: it is neither an upper bound nor
  an area-weighted mean. The paper's fluxes come from the same emitter values:
  its December means (0.55 and 0.54 g N₂O-N ha⁻¹ d⁻¹) and cumulative totals
  (20.1 and 11.5 g N₂O-N ha⁻¹) reproduce from `Qdripemitter.csv`. The
  archived processing script, `upscaling_flux.R` (figshare file 47502902,
  md5 `78171907905fa577f4f99c9fd3382da7`), shows the same step: it computes
  cumulative sums across the three collars but keeps the maximum of the
  weighted chamber fluxes, not their sum. It weights each collar by a
  wetted disk around the emitter (radial weighting) and divides by 12.56 m²
  per array, whereas `Qdripemitter.csv` uses the 198 cm² chamber rectangle
  and expresses the result per 990 cm², so that script as written does not
  reproduce the archived emitter file; the paper's Fig. 2 also suggests a
  rectangular layout. Whether taking the maximum was intended is not
  stated. The published layout alone does not fix an area-weighted
  whole-orchard estimate: the rectangle
  reaches 2 m from the row while half the row spacing is 3.2 m, the paper
  calls 150 cm the alley centre, and its unit tree area (37.46 m² from
  about 267 trees ha⁻¹) differs from 4.3 m × 6.4 m = 27.5 m², so how much
  of the orchard floor the three positions represent is unclear. The
  estimates in "Equal and area-weighted N₂O estimates" rest on assumptions
  stated there. Neither the paper's main text nor the archive gives bulk
  density to 30 cm for this site. The data support the compost-vs-control
  contrast, not a field-scale stock, and a field-scale flux only under a
  stated spatial assumption.
- **Fertigation characterization.** The ≈195 kg N ha⁻¹ is delivered across
  ~14 small fertigation events, not a single application — relevant because
  N₂O responds to the pulse structure, not just the seasonal total.
- **Perennial orchard.** Established almond; there is no annual
  planting/harvest cycle. Any planting/harvest representation downstream is
  a modeling convenience, not an observation in this dataset.

## Equal and area-weighted N₂O estimates

The curated `N2O_flux` rows keep the archive's emitter values unchanged.
`weight_chamber_n2o.R` recomputes an equal-weight and three area-weighted
alternatives from the three chamber fluxes in `QdripZone.csv` and writes
them beside the published value in `n2o_flux_chamber_weighting.csv`. These
are **derived estimates that rest on the spatial assumptions below, not
observations**, and they are not in `data/`.

### Assumptions

Following the rectangular layout in Fig. 2 of Nichols et al. (2024):

- the orchard floor is symmetric across the tree row, so one side stands
  for both;
- wetting is continuous along the drip line, and the array at one emitter
  represents the fluxes along it;
- flux varies linearly between the chambers at 0, 50 and 150 cm from the
  emitter, across the row;
- flux beyond 150 cm equals the 150 cm flux.

Trapezoidal integration perpendicular to the drip line, from the emitter
out to a half width W, gives each chamber half of each interval it bounds,
and the 150 cm chamber also the remaining W − 1.5 m. Each weight is that
width divided by W:

| Weighting | W (m) | 0 cm | 50 cm | 150 cm |
|---|---:|---:|---:|---:|
| Equal chamber weights | — | 33.3% | 33.3% | 33.3% |
| Measured transect | 1.5 | 0.25 m (16.7%) | 0.75 m (50.0%) | 0.50 m (33.3%) |
| Wetted strip | 2.0 | 0.25 m (12.5%) | 0.75 m (37.5%) | 1.00 m (50.0%) |
| Full orchard | 3.2 | 0.25 m (7.81%) | 0.75 m (23.44%) | 2.20 m (68.75%) |

The transect stops at the outermost chamber; the strip reaches 2 m, the
across-row extent of the paper's 3.7 m × 2 m emitter rectangle; the full
orchard reaches 3.2 m, half the 6.4 m row spacing and so the alley
midpoint. In the full-orchard weighting 1.7 m of the 3.2 m, 53% of the
orchard floor, is unsampled and carries the 150 cm flux; that extrapolation
is the largest uncertainty in the estimate.

### Results

Treatment means over the 9 dates and 3 arrays (27 cases per treatment), in
g N₂O-N ha⁻¹ d⁻¹. These are means of sampling-date fluxes, not
time-integrated totals; the dates are unevenly spaced.

| Estimate | No Compost | Compost | Lower with compost |
|---|---:|---:|---:|
| Published emitter value (highest chamber / 5) | 2.23 | 1.28 | 43% |
| Equal chamber weights (derived) | 5.48 | 3.47 | 37% |
| Measured transect, 1.5 m (derived) | 4.61 | 3.47 | 25% |
| Wetted strip, 2 m (derived) | 4.47 | 3.67 | 18% |
| Full orchard, 3.2 m (derived) | 4.32 | 3.90 | 10% |
| *Single chamber, 0 cm* | 8.80 | 3.06 | 65% |
| *Single chamber, 50 cm* | 3.57 | 3.05 | 14% |
| *Single chamber, 150 cm* | 4.07 | 4.29 | −5% |

Compost lowers mean N₂O under every weighting, but by 10% to 43%. The
reduction is concentrated at the emitter (65% at 0 cm, 14% at 50 cm, and
5% higher with compost at 150 cm), so the more weight a scheme gives the
outer chamber, the smaller the contrast.

The full-orchard (3.2 m) weighting is the proposed working estimate for
field-scale practice-change comparisons
([ccmmf/cal-val-data#27](https://github.com/ccmmf/cal-val-data/pull/27)).
It is an estimate under the assumptions above, not a measured field-scale
flux, and the contrast it gives depends on them.

### Where the derived values are kept

The derived estimates stay in this folder rather than in
`data/observations.csv`:

- the curated tables are generated from the workbook, which this analysis
  does not edit, and a hand edit to `data/` would be lost on the next
  ingest;
- as extra `N2O_flux` rows they would sit beside the published rows with
  the same site, treatment, replicate and date, and any consumer that
  selects Modesto N₂O by dataset and variable would count each case twice;
- they depend on spatial assumptions, not on a measurement.

`n2o_flux_chamber_weighting.csv` has one row per date, treatment and
replicate array (54 rows): `chamber_0cm`, `chamber_50cm` and
`chamber_150cm` (the archive's `n2oN_rect_mg_ha_day` ÷ 1000),
`highest_chamber_cm`, `published_emitter` (`n2oN_emitter_mg_ha_day` ÷ 1000,
the curated value before rounding to 2 decimals), the four `derived_`
estimates, and `units`, which is `g N2O-N ha-1 day-1` on every row, the
curated `reported_units`. Values are rounded to 4 decimals, which is exact
for the chamber and published values. `tests/testthat/test-nichols-modesto.R`
checks that the curated rows still equal the published column and that the
derived columns follow the weights above.

### Reproduce

```sh
cd data_raw/nichols_modesto_2024
Rscript weight_chamber_n2o.R
```

Needs `dplyr`, `readr` and `tidyr`. The script reads `QdripZone.csv`
(figshare file 47518430, md5 `74567475f426b4bcfa59c76d221eaf70`) and
`Qdripemitter.csv` (figshare file 47518427, md5
`af61c375c29720b1d51ce8203f709667`) from the USDA Ag Data Commons record,
downloading both to temporary files and stopping on an md5 mismatch.
It keeps the 2019 season (the 9 curated dates), maps block `2` to
`no_compost` and `2C` to `compost`, and checks that there are 54
date × replicate cases with all three chambers, that every zero chamber
flux has a negative slope, and that every published value equals the
highest chamber divided by 5. It prints the counts above, the weights and
the treatment means, and writes `n2o_flux_chamber_weighting.csv`.

---

## Per-row provenance

`fill_status` records the source of each value:

- Archive-sourced rows (N₂O chamber + single-timepoint soil from the USDA
  Ag Data Commons record) carry the archive fill code.
- Values taken from the paper text/tables where not in the archive carry
  `PAPER_TEXT`.

(Exact `fill_status` codes follow whatever the workbook records for each
row; confirm against the `observations` tab on ingest.)

---

## Open follow-ups

- Correct the workbook's `static_chamber_N2O` methods row and the N₂O row
  notes, which still describe an upscaling across the three collar zones,
  to say the curated value is one fifth of the highest chamber.
- Decide whether the full-orchard estimate should also be curated. If so,
  it goes through the workbook as separate rows with their own method,
  `fill_status = SCRIPTED_DERIVED` and the same units, and consumers then
  need to select N₂O rows by method.
- Ask the authors whether taking the maximum, rather than the sum, of the
  weighted chamber fluxes was intended.
- Recover the chamber fluxes floored at zero from the archived negative
  slopes, or ask the authors for them, and check how much they change the
  chamber and derived means above; the published means cannot change.
- Change the workbook `coverage` tab's Perennial woody N₂O magnitude cell,
  which still exports to `data/coverage.csv` as 1, to match the README
  table, which marks it limited.
- Revisit `reports/site-level-data.qmd`, whose A6 figure plots Modesto with
  the Bouldin chamber N₂O on one scale, so that it says the Modesto values
  are one fifth of the highest chamber, not field scale fluxes.

---

## Related resource

The Modesto site is also configured as a SIPNET run in `ccmmf/workflows`
(`examples/modesto_ncycle`), where its management is assembled from the
statewide monitoring product + fertilization parquet for the model side.
That is a **model configuration**, not a data source — the observations in
this dataset come only from the Nichols paper and the USDA Ag Data Commons
archive above.
