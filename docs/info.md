# TIMEPIVOT WATCHLAB

## How it works

TIMEPIVOT WATCHLAB is a digital timing-measurement engine for mechanical watch escapement impulses. It receives a conditioned digital pulse from an external microphone/amplifier/comparator front end. The input is synchronised to the ASIC clock, and rising edges are used to measure the interval between successive impulses.

The selected beat rate determines the expected interval. The design also compares successive measured intervals to produce an alternating-interval difference, tracks statistics over 16 intervals, and latches flags for missing or abnormal impulses.

The ASIC is digital only. A microphone, analogue amplification, filtering and comparator are external and are not included in this chip.

## Beat-rate selection

`ui_in[5:3]` selects the nominal beat rate:

| Select | BPH |
|---|---:|
| 000 | 18,000 |
| 001 | 19,800 |
| 010 | 21,600 |
| 011 | 25,200 |
| 100 | 28,800 |
| 101 | 36,000 |
| 110–111 | Reserved |

Expected interval values are precomputed for the 25.175 MHz clock currently specified in `info.yaml`. The clock must be confirmed against the actual workshop/shuttle configuration before fabrication.

## GPIO

| Pin | Function |
|---|---|
| UI0 | WATCH_IN: conditioned digital impulse |
| UI1 | ENABLE |
| UI2 | CLEAR |
| UI3–UI5 | BPH selection |
| UI6 | TX_REQ: rising-edge UART request |
| UI7 | Reserved diagnostic input |
| UO0 | UART_TX |
| UO1 | Measurement valid |
| UO2 | Dropout flag |
| UO3 | Beat-error result valid |
| UO4 | Abnormal interval flag |
| UO5 | Ready |
| UO6 | 16-sample statistics valid |
| UO7 | Invalid BPH selection |

All bidirectional pins are unused.

## UART packet

UART uses 115200 nominal baud, 8 data bits, no parity and one stop bit. A rising edge on `TX_REQ` requests an eight-byte packet, provided a measurement is valid:

1. `0xA5` header
2. Latest interval, bits 23:16
3. Latest interval, bits 15:8
4. Latest interval, bits 7:0
5. Beat-error interval difference, bits 23:16
6. Beat-error interval difference, bits 15:8
7. Beat-error interval difference, bits 7:0
8. Status flags

The external host converts cycle counts to time units and can calculate seconds/day. The current ASIC does not implement floating-point rate conversion.

## How to test

Run the repository's Cocotb test workflow. The starter tests cover reset/idle UART state, reserved beat-rate selection and basic pulse capture. They are not exhaustive verification.

Before fabrication, extend verification to check exact cycle counts for each supported BPH, alternating interval beat error, dropout timeout, abnormal interval boundaries, UART byte order and baud timing, reset during transmission, and counter saturation.

## Limitations

- The sensor and analogue signal-conditioning chain are external.
- The design measures impulse timing; it does not directly measure balance amplitude.
- Beat error is implemented as the absolute difference between consecutive interval measurements.
- The 25.175 MHz clock is inherited from the existing project template and must be confirmed for the intended shuttle.
- The design must pass the actual GF180MCU GDS flow and precheck and be reviewed for 1x1 area/timing before submission.
