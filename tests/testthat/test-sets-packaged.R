## The sets shipped in the package: each must load against the plant fieldtrial
## is pinned to, reach plant with every value it names, and say where each value
## came from. Drivers are left out here, since they need a download.

test_that("every packaged set loads without its drivers", {
  for (name in list_sets()) {
    expect_s3_class(parameter_set(name, drivers = FALSE), "fieldtrial_set")
  }
})

test_that("the Alice Springs mulga set carries its traits and its hydraulic proxy", {
  set <- parameter_set("mulga_alice_springs", drivers = FALSE)
  pars <- set$p$strategies[[1]]$pars
  expect_equal(pars$lma, 0.4579142)
  expect_equal(pars$rho, 950)
  expect_equal(pars$vcmax_25, 174)
  ## The measured branch Huber value, a whole-stem value on plant's uniform stem.
  expect_equal(pars$theta_tip, 1.57e-3)
  expect_equal(pars$hmat, 2.5)
  ## The stem curve's P50 is the proxy, through the trade-off at the default
  ## K_s; the root curve's directly.
  expect_equal(pars$stem_P50, 6.7, tolerance = 1e-12)
  expect_equal(pars$root_P50, 6.7)
  expect_equal(sum(set$env$get_soil_layer_widths()), 1.0)
  expect_null(set$events)
  expect_match(set$meta$tradeoff_coefficients$B_Hv1$source, "^PROXY")
})

test_that("mulga_delta shares mulga_alice_springs's species and differs in site", {
  delta <- parameter_set("mulga_delta", drivers = FALSE)
  alice <- parameter_set("mulga_alice_springs", drivers = FALSE)
  expect_identical(delta$p$strategies[[1]]$pars, alice$p$strategies[[1]]$pars)
  ## Values and their sources, not just the built parameters.
  for (block in c("traits", "pars", "tradeoff_coefficients")) {
    expect_identical(delta$meta[[block]], alice$meta[[block]], label = block)
  }
  ## The monitoring site's location is published to 0.1 degree only.
  for (x in c(delta$meta$site$latitude, delta$meta$site$longitude)) {
    expect_equal(x, round(x, 1))
  }
  ## Alice Springs' soil column, carried over in the absence of Delta data.
  expect_identical(delta$env$get_soil_layer_widths(), alice$env$get_soil_layer_widths())
  expect_identical(delta$env$get_soil_water_state(), alice$env$get_soil_water_state())
  value <- function(soil) lapply(soil, `[[`, "value")
  expect_identical(value(delta$meta$environment$soil), value(alice$meta$environment$soil))
})

test_that("the alpine ash set carries its site values and proxies", {
  set <- parameter_set("alpine_ash_tumbarumba", drivers = FALSE)
  pars <- set$p$strategies[[1]]$pars
  expect_equal(pars$lma, 1 / 4.85, tolerance = 1e-5)
  expect_equal(pars$vcmax_25, 81.5)
  expect_equal(pars$jmax_25, 194.6)
  ## A basal (stem-base disk) Huber value, likewise.
  expect_equal(pars$theta_tip, 2.594186e-04)
  ## E. regnans stem P50 scaled by the two species' leaf P50s.
  expect_equal(pars$stem_P50, 4.98 * 3.42 / 3.21, tolerance = 1e-5)
  expect_equal(pars$root_P50, 4.98 * 3.42 / 3.21, tolerance = 1e-5)
  expect_equal(pars$hmat, 26.62)
  ## The set's graded 2 m profile, not plant's default 1.5 m column.
  expect_identical(set$env$get_soil_layer_widths(), soil_widths_graded(2.0, 5, 0.02))
  expect_match(set$meta$tradeoff_coefficients$B_Hv1$source, "^DERIVED PROXY")
  expect_match(set$meta$pars$hmat$source, "^DERIVED")
})

test_that("every packaged set names its root profile", {
  ## Jackson et al. 1997's profiles: trees at plant's 1.5 m rooting depth,
  ## desert at the mulga sets' 1.0 m column.
  expected <- list(alpine_ash_tumbarumba = c(eta = 1, depth = 1.5),
                   mulga_alice_springs = c(eta = 0.86, depth = 1.0),
                   mulga_delta = c(eta = 0.86, depth = 1.0))
  expect_setequal(list_sets(), names(expected))
  for (name in names(expected)) {
    set <- parameter_set(name, drivers = FALSE)
    pars <- set$p$strategies[[1]]$pars
    expect_equal(pars$root_depth_shape_eta, expected[[name]][["eta"]], label = paste(name, "eta"))
    expect_equal(pars$rooting_depth_max, expected[[name]][["depth"]], label = paste(name, "rooting_depth_max"))
    expect_match(set$meta$pars$root_depth_shape_eta$source, "Jackson-1997")
  }
  delta <- parameter_set("mulga_delta", drivers = FALSE)
  for (key in c("depth", "soil_moist_sat")) {
    expect_match(delta$meta$environment$soil[[key]]$source, "^CARRIED OVER", label = key)
  }
})

test_that("every packaged set takes the height-leaf area allometry of Falster-2018", {
  for (name in list_sets()) {
    pars <- parameter_set(name, drivers = FALSE)$p$strategies[[1]]$pars
    expect_equal(pars$a_l1, 2.17, label = paste(name, "a_l1"))
    expect_equal(pars$a_l2, 0.5, label = paste(name, "a_l2"))
    expect_equal(pars$L_tip, 0.002, label = paste(name, "L_tip"))
  }
})
