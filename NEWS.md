# fieldtrial 0.1.0

The first tagged release, built and checked against plant 3.0.0 (TF24 v19), which it pins by tag.

It holds:

* Three parameter sets, each a YAML record that cites a source for every value: `mulga_alice_springs`, `mulga_delta` and `alpine_ash_tumbarumba`. `list_sets()` names them, `parameter_set()` loads one as the four inputs of `plant::run()`, `run_set()` runs it, and `check_set()` refuses a set recorded against a different scientific version of the model than the installed plant's.
* The recommended trait trade-offs, `tradeoffs()`, with every coefficient's units and source in `tradeoff_table()`.
* Climate adapters that build the daily driver table plant reads (`met_from_worldclim()`, `met_from_monthly()`, `met_daily_from_subdaily()`), `apply_drivers()` to write a table into an environment, and the rainfall pulse generators `pulse_series_*()`.

Known at this release:

* The two mulga sets barely reproduce on plant 3.0.0. Their tallest cohorts reach the height at maturity only after 24 and 26 years, and offspring production is far below replacement, so close to zero that it is not determined at the default tolerances. `PLAN.md` records the question as open; do not calibrate against these two sets until it is settled.
* A stand gradient of a set's run needs `ode_soil_uptake_response = FALSE` in its control, because plant 3.0.0 refuses to differentiate a run whose soil substeps took the root uptake's slopes.
