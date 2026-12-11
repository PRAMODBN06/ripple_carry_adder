
/*
 * Copyright (c) 2026 Pramod B N
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

`timescale 1ns / 1ps

module tb;

    // Tiny Tapeout input signals
    reg [7:0] ui_in;
    reg [7:0] uio_in;

    // Tiny Tapeout output signals
    wire [7:0] uo_out;
    wire [7:0] uio_out;
    wire [7:0] uio_oe;

    // Clock, reset and enable
    reg clk;
    reg rst_n;
    reg ena;

    // GF180 gate-level power connections
`ifdef GL_TEST
    wire VPWR = 1'b1;
    wire VGND = 1'b0;
`endif

    // Instantiate the Popcount design
    tt_um_pramodbn06_popcount128 user_project (

`ifdef GL_TEST
        .VPWR(VPWR),
        .VGND(VGND),
`endif

        .ui_in(ui_in),
        .uo_out(uo_out),

        .uio_in(uio_in),
        .uio_out(uio_out),
        .uio_oe(uio_oe),

        .ena(ena),
        .clk(clk),
        .rst_n(rst_n)
    );

    // Waveform generation
    initial begin
        $dumpfile("tb.fst");
        $dumpvars(0, tb);
    end

endmodule

`default_nettype wire
