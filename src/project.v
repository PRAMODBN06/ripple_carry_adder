/*
 * Copyright (c) 2026 Your Name
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

module tt_um_yourgithubusername_popcount128 (
    input  wire [7:0] ui_in,    // 8-bit data input, one byte per accepted clock
    output wire [7:0] uo_out,   // Final 0..128 population count
    input  wire [7:0] uio_in,   // uio[0]=VALID, uio[1]=START
    output wire [7:0] uio_out,  // uio[2]=DONE, uio[3]=BUSY
    output wire [7:0] uio_oe,   // Active-high output enable
    input  wire       ena,      // Unused; design is always selected when active
    input  wire       clk,
    input  wire       rst_n     // Active-low asynchronous reset
);

    // Control inputs on the bidirectional GPIO bank.
    wire start;
    wire valid;
    assign start = uio_in[1];
    assign valid = uio_in[0];

    // State for sixteen accepted bytes (16 * 8 = 128 input bits).
    reg [7:0] accumulator;
    reg [7:0] result;
    reg [3:0] chunks_received;
    reg       busy;
    reg       done;

    // Combinational population count of one 8-bit input byte.
    function [3:0] popcount8;
        input [7:0] data;
        integer bit_index;
        begin
            popcount8 = 4'd0;
            for (bit_index = 0; bit_index < 8; bit_index = bit_index + 1) begin
                popcount8 = popcount8 + {3'b000, data[bit_index]};
            end
        end
    endfunction

    wire [3:0] byte_count;
    assign byte_count = popcount8(ui_in);

    // Accept one byte on each rising clock edge where BUSY and VALID are high.
    // START has priority and restarts/clears any current transaction.
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            accumulator    <= 8'd0;
            result         <= 8'd0;
            chunks_received <= 4'd0;
            busy           <= 1'b0;
            done           <= 1'b0;
        end else begin
            // DONE is a one-clock-cycle pulse.
            done <= 1'b0;

            if (start) begin
                accumulator     <= 8'd0;
                result          <= 8'd0;
                chunks_received <= 4'd0;
                busy            <= 1'b1;
                done            <= 1'b0;
            end else if (busy && valid) begin
                if (chunks_received == 4'd15) begin
                    // Sixteenth byte: publish the complete 128-bit result.
                    result          <= accumulator + {4'd0, byte_count};
                    accumulator     <= 8'd0;
                    chunks_received <= 4'd0;
                    busy            <= 1'b0;
                    done            <= 1'b1;
                end else begin
                    accumulator    <= accumulator + {4'd0, byte_count};
                    chunks_received <= chunks_received + 1'b1;
                end
            end
        end
    end

    // Eight-bit result can represent the full range 0 through 128.
    assign uo_out = result;

    // uio_out[3] = BUSY, uio_out[2] = DONE, uio_out[1:0] = 0.
    assign uio_out = {4'b0000, busy, done, 2'b00};

    // Drive only bidirectional pins 2 and 3 as outputs.
    // Pins 0 and 1 remain inputs for VALID and START.
    assign uio_oe = 8'b00001100;

    // Unused inputs are intentionally consumed to avoid lint warnings.
    wire _unused = &{ena, uio_in[7:2], 1'b0};

endmodule

`default_nettype wire
