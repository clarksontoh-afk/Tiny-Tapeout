# TIMEPIVOT WATCHLAB

A Tiny Tapeout digital ASIC project for measuring mechanical watch escapement timing.

## Features

- Asynchronous watch-pulse synchronisation and edge detection
- Interval measurement using the ASIC system clock
- Selectable nominal rates: 18,000 to 36,000 BPH
- Alternating interval difference as a beat-error indicator
- Interval average, minimum and maximum tracking
- Missing impulse and abnormal interval flags
- UART measurement packet output

## Hardware

The ASIC accepts a digital pulse from an external microphone, amplifier and comparator front end. Do not connect a raw microphone directly to the digital GPIO.

The external host (for example, an STM32 or Raspberry Pi Pico) can convert cycle counts into milliseconds and seconds/day, log measurements and provide a user interface.

## Build and test

Use the Tiny Tapeout GF180MCU project environment associated with this repository. Run Cocotb tests from `test/`, then inspect the GitHub Actions results for lint, synthesis, timing, GDS and precheck status.

Do not submit for fabrication until the exact shuttle clock, PDK, tile allocation and pinout have been confirmed with the workshop organisers.

See [docs/info.md](docs/info.md) for the pinout and UART packet definition.
