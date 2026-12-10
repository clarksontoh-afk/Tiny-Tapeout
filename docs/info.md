# TIMEPIVOT WATCHLAB

## How it works

TIMEPIVOT WATCHLAB is a small digital watch-timing diagnostic engine. It receives a conditioned digital pulse from an external microphone/comparator front end. The pulse stream represents detected escapement impulses from a mechanical watch.

The design synchronises the asynchronous input to the system clock, measures the number of clock cycles between consecutive impulses, compares intervals with the selected beat rate, compares alternating intervals to estimate beat error, tracks interval statistics, and detects missing or abnormal impulses.

The design is digital only. A microphone, analogue amplification, filtering and threshold comparator are external components.

## Beat-rate selection

The `ui_in[5:3]` input selects the nominal beat rate:

| Selection | Beat rate |
|---|---:|
| 000 | 18,000 BPH |
| 001 | 19,800 BPH |
| 010 | 21,600 BPH |
| 011 | 25,200 BPH |
| 100 | 28,800 BPH |
| 101 | 36,000 BPH |
| 110–111 | Reserved / invalid |

Expected interval is calculated as `clock_hz * 3600 / BPH`. The implementation uses precomputed integer cycle counts for the configured 25.175 MHz clock.

## GPIO

| Pin | Function |
|---|---|
| UI0 | WATCH_IN |
| UI1 | ENABLE |
| UI2 | CLEAR |
| UI3–UI5 | BPH selection |
| UI6 | UART transmission request |
| UI7 | Diagnostic mode (reserved) |
| UO0 | UART TX |
| UO1 | Measurement valid |
| UO2 | Dropout flag |
| UO3 | Beat-error result valid |
| UO4 | Abnormal interval flag |
| UO5 | Ready |
| UO6 | Measurement complete indicator |
| UO7 | Invalid configuration |

Bidirectional pins are unused.

## UART packet

A transmission request sends eight bytes:

1. `0xA5` packet header
2. Latest interval, bits 23:16
3. Latest interval, bits 15:8
4. Latest interval, bits 7:0
5. Beat-error interval, bits 23:16
6. Beat-error interval, bits 15:8
7. Beat-error interval, bits 7:0
8. Status flags

UART format is 115200 baud, 8 data bits, no parity, one stop bit. The host must know the configured ASIC clock to decode timing counts into seconds.

## How to test

Run the Cocotb tests from the `test` directory using the repository's normal Tiny Tapeout development environment.

The testbench covers reset/idle behaviour, pulse-driven measurement-valid behaviour and invalid beat-rate selection. Additional tests should be added for exact interval accuracy, alternating tick/tock beat error, dropout timeout, UART packet integrity and counter rollover before a fabrication submission.

## Limitations

- The microphone and analogue signal conditioning are external.
- The current implementation measures digital impulse timing; it does not directly measure balance amplitude.
- Rate conversion into seconds per day is intended for an external microcontroller.
- The clock frequency must match the `clock_hz` setting and the actual shuttle configuration.
- The design is an initial educational RTL implementation and must pass simulation, synthesis, timing and Tiny Tapeout precheck before fabrication.
