
import random
import cocotb
from cocotb.triggers import Timer

async def clock_cycle(dut):
    dut.clk.value = 0
    await Timer(5, unit="ns")
    dut.clk.value = 1
    await Timer(5, unit="ns")


async def reset_dut(dut):
    dut.rst_n.value = 0
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0

    await clock_cycle(dut)
    await clock_cycle(dut)

    dut.rst_n.value = 1
    await clock_cycle(dut)


async def run_popcount(dut, data):
    # Start a new transaction
    dut.uio_in.value = 0b00000010
    await clock_cycle(dut)

    dut.uio_in.value = 0

    # Send 128 bits, MSB first
    for bit in data:
        dut.ui_in.value = bit
        await clock_cycle(dut)

    # Wait for output phase
    result_bits = []

    for _ in range(8):
        await clock_cycle(dut)

        valid = int(dut.uio_out.value) >> 2 & 1

        assert valid == 1, "OUTPUT_VALID was not asserted"

        result_bit = int(dut.uo_out.value) & 1
        result_bits.append(result_bit)

    # Reconstruct LSB-first output
    result = sum(bit << i for i, bit in enumerate(result_bits))

    expected = sum(data)

    assert result == expected, (
        f"Expected {expected}, received {result}"
    )

    assert (int(dut.uio_out.value) >> 4) & 1 == 1, (
        "DONE was not asserted"
    )


@cocotb.test()
async def popcount_verification(dut):

    await reset_dut(dut)

    test_vectors = [
        [0] * 128,
        [1] * 128,
        [i % 2 for i in range(128)],
        [1 if i < 75 else 0 for i in range(128)]
    ]

    random.seed(42)

    for _ in range(20):
        test_vectors.append(
            [random.randint(0, 1) for _ in range(128)]
        )

    for data in test_vectors:
        await run_popcount(dut, data)

    dut._log.info(
        "ALL SERIAL 128-BIT POPCOUNT TESTS PASSED"
    )
