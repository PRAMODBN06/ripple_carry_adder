# 128-bit Serial Popcount

## How it works

This project implements a 128-bit serial population counter (Popcount) using Verilog.

The design receives a 128-bit input stream, one bit per clock cycle, through `ui_in[0]`.

The operation works as follows:

1. The START signal is asserted through `uio_in[1]` to begin a new operation.
2. The circuit receives 128 serial input bits, one bit on each rising clock edge.
3. It counts the number of bits that are equal to 1.
4. After receiving all 128 bits, it prepares the 8-bit count result.
5. The result is transmitted serially through `uo_out[0]`, least significant bit first.

The status signals are:

- `uio_out[2]` – OUTPUT_VALID: indicates that the serial output bit is valid.
- `uio_out[3]` – BUSY: indicates that the circuit is processing an operation.
- `uio_out[4]` – DONE: indicates that the final output bit has been transmitted.

The clock and active-low reset are provided through the standard Tiny Tapeout interface.

## How to test

The design can be tested using the supplied Cocotb testbench.

The testbench verifies the Popcount operation using several input patterns:

- All 128 bits set to 0.
- All 128 bits set to 1.
- Alternating 0s and 1s.
- A pattern containing 75 set bits.
- Multiple randomly generated 128-bit input sequences.

For each test, the testbench sends the input serially, collects the 8-bit output, reconstructs the result, and compares it against the expected number of set bits.

## External hardware

No additional external hardware is required for simulation. The design uses the standard Tiny Tapeout clock, reset, input, output, and bidirectional GPIO interface.
