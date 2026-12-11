# SPDX-FileCopyrightText: © 2026 Your Name
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge, RisingEdge, Timer


START = 0b10  # uio_in[1]
VALID = 0b01  # uio_in[0]


def busy(dut):
    return (int(dut.uio_out.value) >> 3) & 1


def done(dut):
    return (int(dut.uio_out.value) >> 2) & 1


async def drive_cycle(dut, data=0, control=0):
    """Drive signals before a rising edge and sample after sequential updates."""
    await FallingEdge(dut.clk)
    dut.ui_in.value = data
    dut.uio_in.value = control
    await RisingEdge(dut.clk)
    await Timer(1, unit="ns")


async def send_word(dut, data_bytes, insert_gaps=False):
    """Send exactly 16 bytes and check the completed 128-bit Popcount."""
    assert len(data_bytes) == 16

    # START must be a one-clock pulse. It clears and arms the accumulator.
    await drive_cycle(dut, data=0, control=START)
    assert busy(dut) == 1
    assert done(dut) == 0

    expected = 0
    for index, byte in enumerate(data_bytes):
        await drive_cycle(dut, data=byte, control=VALID)
        expected += byte.bit_count()

        # Invalid cycles must not add their DATA value to the accumulator.
        # Do not insert a gap after byte 16, otherwise DONE would be cleared.
        if insert_gaps and index < 15 and index % 3 == 0:
            await drive_cycle(dut, data=0xFF, control=0)
            assert busy(dut) == 1
            assert done(dut) == 0

    actual = int(dut.uo_out.value)
    assert actual == expected, f"Expected {expected}, got {actual}"
    assert done(dut) == 1
    assert busy(dut) == 0

    # DONE must deassert on the next clock; result must remain available.
    await drive_cycle(dut, data=0, control=0)
    assert done(dut) == 0
    assert busy(dut) == 0
    assert int(dut.uo_out.value) == expected


@cocotb.test()
async def test_128bit_popcount(dut):
    dut._log.info("Starting 128-bit Popcount verification")

    # 10 us period = 100 kHz, matching info.yaml clock_hz.
    clock = Clock(dut.clk, 10, unit="us")
    cocotb.start_soon(clock.start())

    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0

    await ClockCycles(dut.clk, 3)
    await FallingEdge(dut.clk)
    dut.rst_n.value = 1
    await RisingEdge(dut.clk)
    await Timer(1, unit="ns")

    assert int(dut.uio_oe.value) == 0x0C
    assert int(dut.uo_out.value) == 0
    assert busy(dut) == 0
    assert done(dut) == 0

    # VALID while idle must be ignored.
    await drive_cycle(dut, data=0xFF, control=VALID)
    assert busy(dut) == 0
    assert int(dut.uo_out.value) == 0

    # Exercise all 256 possible byte values, repeated across all 16 chunks.
    for byte in range(256):
        await send_word(dut, [byte] * 16)

    # Check a nonuniform word and gaps where VALID=0.
    await send_word(dut, list(range(16)), insert_gaps=True)

    # Check restarting an unfinished word with a new START pulse.
    await drive_cycle(dut, data=0, control=START)
    for _ in range(5):
        await drive_cycle(dut, data=0xFF, control=VALID)
    assert busy(dut) == 1

    # Restart: the five earlier bytes must be discarded.
    await drive_cycle(dut, data=0, control=START)
    assert busy(dut) == 1
    assert done(dut) == 0
    assert int(dut.uo_out.value) == 0

    # Sixteen bytes containing one set bit each produce 16.
    for _ in range(16):
        await drive_cycle(dut, data=0x01, control=VALID)

    assert int(dut.uo_out.value) == 16
    assert done(dut) == 1
    assert busy(dut) == 0

    await drive_cycle(dut, data=0, control=0)
    assert done(dut) == 0
    assert int(dut.uo_out.value) == 16

    dut._log.info("ALL 128-BIT POPCOUNT TESTS PASSED")
