import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles

# 39.720 ns = 25.176 MHz, very close to the configured 25.175 MHz.
# Use an even integer period in ps because Cocotb 2.x requires an
# integer half-period when period_high is not explicitly supplied.
CLOCK_PERIOD_PS = 39720

async def reset_dut(dut):
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 5)
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 5)

@cocotb.test()
async def test_reset_and_uart_idle(dut):
    cocotb.start_soon(
        Clock(dut.clk, CLOCK_PERIOD_PS, unit="ps").start()
    )
    await reset_dut(dut)
    assert int(dut.uio_oe.value) == 0
    assert int(dut.uio_out.value) == 0
    assert (int(dut.uo_out.value) & 0x01) == 1

@cocotb.test()
async def test_invalid_bph_selection(dut):
    cocotb.start_soon(
        Clock(dut.clk, CLOCK_PERIOD_PS, unit="ps").start()
    )
    await reset_dut(dut)
    # UI[5:3] = 110 is reserved; CONFIG_ERR is uo_out[7].
    dut.ui_in.value = 0b00110000
    await ClockCycles(dut.clk, 3)
    assert (int(dut.uo_out.value) & 0x80) != 0

@cocotb.test()
async def test_pulse_capture_and_measurement_valid(dut):
    cocotb.start_soon(
        Clock(dut.clk, CLOCK_PERIOD_PS, unit="ps").start()
    )
    await reset_dut(dut)

    # Enable measurement, choose 28,800 BPH (UI[5:3] = 100).
    dut.ui_in.value = 0b00100010
    await ClockCycles(dut.clk, 5)

    # Two clean rising edges separated by enough clock cycles
    # for the two-flop synchroniser and edge detector.
    dut.ui_in.value = 0b00100011
    await ClockCycles(dut.clk, 5)
    dut.ui_in.value = 0b00100010
    await ClockCycles(dut.clk, 35)
    dut.ui_in.value = 0b00100011
    await ClockCycles(dut.clk, 5)
    dut.ui_in.value = 0b00100010
    await ClockCycles(dut.clk, 5)

    assert (int(dut.uo_out.value) & 0x02) != 0
