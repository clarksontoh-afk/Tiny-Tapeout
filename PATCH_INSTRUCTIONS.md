# Applying the TIMEPIVOT WATCHLAB patch

This patch is prepared against the public repository structure observed at:
https://github.com/clarksontoh-afk/Tiny-Tapeout

## Replace existing files

Replace these files in your repository with the same paths from this ZIP:

- `info.yaml`
- `src/project.v`
- `test/Makefile`
- `test/tb.v`
- `test/test.py`
- `docs/info.md`
- `README.md`

## Add new files

Add these files under `src/`:

- `pulse_sync.v`
- `beat_rate.v`
- `timestamp.v`
- `beat_error.v`
- `statistics.v`
- `dropout.v`
- `uart.v`

## Remove from active design

- `src/hvsync_generator.v` is no longer used. You may delete it, or leave it in the repository as an unused historical file. It is removed from `info.yaml` and the simulation source list.

## Do not change

Preserve your existing:

- `.github/workflows/`
- `.devcontainer/`
- `.vscode/`
- PDK-specific workflow configuration
- GF180MCU setup

## Important review notes before fabrication

1. `clock_hz` remains 25,175,000 because that is the value currently present in the repository. Confirm it is the actual clock used by the workshop/shuttle.
2. The PDK workflow remains GF180MCU. Confirm this is the process assigned to your NUS workshop.
3. The 1x1 allocation is retained. The design has not yet been proven to fit.
4. This is an initial RTL patch, not a verified tapeout release. Run the repository's actual Cocotb, synthesis, timing, GDS and precheck workflows.
5. The current Cocotb tests are starter smoke tests, not exhaustive verification. In particular, exact beat-error, dropout and UART packet tests should be added before submission.
6. The UART packet sends the latest interval and beat-error cycle counts, not a calibrated seconds/day value.
7. Beat error is the absolute difference between consecutive measured intervals. Confirm the external pulse detector produces one clean event per escapement impulse.
8. The `DIAG_MODE` input is reserved in this first version.
