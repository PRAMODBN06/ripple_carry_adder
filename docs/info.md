
## How it works

This project implements a 128-bit Popcount circuit.

The circuit receives a 128-bit input in sixteen
separate 8-bit chunks through ui_in[7:0].

A START signal is used to begin a new counting
operation. The circuit then accepts one byte
whenever the VALID signal is high.

For every accepted byte, the circuit counts
the number of bits that are equal to logic 1.

The individual byte counts are added together
using an 8-bit accumulator.

After receiving all sixteen bytes, the circuit
produces the final population count through
uo_out[7:0].

The DONE signal indicates that the calculation
is complete, while BUSY indicates that a
calculation is in progress.

## How to test

1. Apply the clock signal.
2. Pull rst_n low to reset the circuit, then
   return it high.
3. Assert START using uio_in[1] for one
   rising clock edge.
4. Apply the first 8-bit input through ui_in[7:0].
5. Assert VALID using uio_in[0] on the
   rising clock edge.
6. Repeat until all sixteen bytes have been
   accepted.
7. Observe DONE through uio_out[2].
8. Read the final Popcount result through
   uo_out[7:0].

Example:

Input: 16 bytes of 11111111
Output: 10000000

The output represents a total of 128 set bits.

BUSY is available at uio_out[3].

## External hardware

No external hardware is required for RTL
simulation.

For physical testing, an external controller
such as an FPGA or microcontroller can provide
the clock, reset, START, VALID and input data.

The controller can read the DONE signal and
the final 8-bit Popcount result.
