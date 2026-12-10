# Applying this TIMEPIVOT WATCHLAB patch

This patch is based on the publicly visible repository configuration at the time it was prepared.

## Replace these existing files

- `info.yaml`
- `src/project.v`
- `test/Makefile`
- `test/test.py`
- `docs/info.md`
- `README.md`

## Add these new files under `src/`

- `pulse_sync.v`
- `beat_rate.v`
- `timestamp.v`
- `beat_error.v`
- `statistics.v`
- `dropout.v`
- `uart.v`

## Preserve these existing files

- `test/tb.v` is compatible with the current top module and is included as a matching copy. Replace only if needed.
- `.github/workflows/` including the existing GF180MCU GDS action.
- `.devcontainer/`
- `.vscode/`
- `LICENSE`
- `.gitignore`

`src/hvsync_generator.v` can remain in the repository but is no longer listed in `info.yaml` or the Makefile.

## Important: not yet verified for fabrication

No local HDL simulator, Cocotb, synthesis or GF180 P&R tool was available when this package was prepared. The RTL has not been run through those tools here. This package is an implementation candidate, not a claim of verified or fabrication-ready silicon.

Before submitting:
1. Confirm 25.175 MHz is the intended clock for this workshop shuttle.
2. Commit the files and inspect the docs and GDS GitHub Actions.
3. Confirm GDS succeeds and inspect the precheck report; all prechecks must pass.
4. Check actual cell utilisation and timing for the 1x1 tile.
5. Run/inspect Cocotb and gate-level tests. The included tests are starter tests, not exhaustive.
6. Do not submit if any precheck or GDS failure remains.

## Design limitations to understand

- Beat rate expected-cycle constants are specific to 25.175 MHz.
- The UART uses integer clock division and is approximately, not exactly, 115200 baud.
- The beat-error output is the absolute difference between successive interval measurements; validate the event interpretation against the watch signal-conditioning front end.
- Dropout/abnormal thresholds are currently fixed at 250,000 cycles.
- The ASIC does not calculate seconds/day or mechanical amplitude.
