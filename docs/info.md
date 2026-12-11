## How it works

This project implements a 128-bit population counter (Popcount). The 128-bit input word is supplied as sixteen 8-bit chunks through `ui_in[7:0]`.

Pulse `START` (`uio_in[1]`) high for one rising clock edge to clear the previous result and begin a new transaction. For each input byte, assert `VALID` (`uio_in[0]`) high on the rising clock edge when `ui_in[7:0]` contains valid data. The circuit counts the set bits in each byte and accumulates the count over sixteen accepted bytes.

After the sixteenth accepted byte, the circuit places the final count (0 through 128) on `uo_out[7:0]`. `DONE` (`uio_out[2]`) pulses high for one clock cycle. `BUSY` (`uio_out[3]`) remains high while a transaction is in progress. The bidirectional output enables drive only `uio[2]` and `uio[3]`; `uio[0]` and `uio[1]` remain inputs.

## How to test

1. Assert active-low reset `rst_n`, then deassert it.
2. Pulse `uio_in[1]` (`START`) high for one rising clock edge.
3. Present each of the sixteen bytes on `ui_in[7:0]` and assert `uio_in[0]` (`VALID`) for the corresponding rising clock edge.
4. Wait for `uio_out[2]` (`DONE`) to go high.
5. Read the 8-bit Popcount result from `uo_out[7:0]`.

The Cocotb test checks all 256 possible byte values repeated across sixteen chunks, a nonuniform input with invalid gaps, and restart behavior.

## External hardware

No external hardware is required for simulation. On a physical chip, an external controller must provide the clock, reset, START, VALID, and sixteen input bytes, then read DONE and the 8-bit result.
