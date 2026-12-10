import cocotb
from cocotb.clock import Clock
from cocotb.triggers import Timer, RisingEdge

CLOCK_PERIOD_NS = 39.721
# Simulation uses accelerated pulse spacing; functional modules are tested
# with short intervals rather than waiting millions of 25.175 MHz cycles.

async def reset_dut(dut):
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await Timer(200, unit="ns")
    dut.rst_n.value = 1
    await Timer(100, unit="ns")

@cocotb.test()
async def test_reset_and_idle_outputs(dut):
    cocotb.start_soon(Clock(dut.clk, CLOCK_PERIOD_NS, unit="ns").start())
    await reset_dut(dut)
    assert int(dut.uio_oe.value) == 0
    assert int(dut.uio_out.value) == 0
    assert int(dut.uo_out.value) & 0x01 == 0x01  # UART idles high

@cocotb.test()
async def test_watch_input_produces_valid_measurement(dut):
    cocotb.start_soon(Clock(dut.clk, CLOCK_PERIOD_NS, unit="ns").start())
    await reset_dut(dut)

    # Enable measurement, select 28,800 BPH (selection 4).
    dut.ui_in.value = 0b00100010
    await Timer(200, unit="ns")

    # The actual interval engine is clock-based. This test checks pulse
    # capture and valid status with a practical simulation interval.
    for _ in range(2):
        dut.ui_in.value = 0b00100011
        await Timer(120, unit="ns")
        dut.ui_in.value = 0b00100010
        await Timer(120, unit="ns")

    await Timer(200, unit="ns")
    assert (int(dut.uo_out.value) & 0x02) != 0

@cocotb.test()
async def test_invalid_bph_selection_flag(dut):
    cocotb.start_soon(Clock(dut.clk, CLOCK_PERIOD_NS, unit="ns").start())
    await reset_dut(dut)
    # 3'b110 and 3'b111 are reserved; UI[5:3] = 110.
    dut.ui_in.value = 0b00110000
    await Timer(100, unit="ns")
    assert (int(dut.uo_out.value) & 0x80) != 0
