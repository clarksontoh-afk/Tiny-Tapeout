# TIMEPIVOT WATCHLAB

A 1x1 Tiny Tapeout digital ASIC prototype for mechanical watch escapement timing diagnostics.

## Functions

- Synchronised digital impulse input
- Interval timestamping
- Selectable nominal beat rates: 18,000–36,000 BPH
- Difference between consecutive intervals (beat-error indicator)
- 16-interval average, minimum and maximum
- Missing impulse and abnormal interval flags
- UART output of latest interval and beat-error data

## External hardware

The ASIC expects a logic-level pulse from an external microphone, amplifier, filter and comparator. Do not connect a raw microphone directly to the digital input.

An external microcontroller can convert measured clock counts to milliseconds and seconds/day, store position measurements and provide a user interface.

## Build

This repository currently uses the GF180MCU Tiny Tapeout GDS workflow. Run the repository's GitHub Actions and inspect the GDS cell usage, area, timing and all precheck results. Passing documentation generation alone does not mean the chip is ready for fabrication.

See `docs/info.md` for GPIO assignments and the UART packet.
