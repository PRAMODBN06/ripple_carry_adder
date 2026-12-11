
/*
 * Copyright (c) 2026 Pramod B N
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

module tt_um_pramodbn06_popcount128 (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,

    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,

    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);

    // Input and control pins
    wire serial_in;
    wire start;

    assign serial_in = ui_in[0];
    assign start     = uio_in[1];

    // Internal registers
    reg [7:0] accumulator;
    reg [7:0] output_shift;

    reg [6:0] bit_index;
    reg [3:0] output_count;

    reg busy;
    reg output_phase;
    reg serial_out;
    reg output_valid;
    reg done;

    // Main sequential logic
    always @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            accumulator  <= 8'd0;
            output_shift <= 8'd0;

            bit_index    <= 7'd0;
            output_count <= 4'd0;

            busy         <= 1'b0;
            output_phase <= 1'b0;

            serial_out   <= 1'b0;
            output_valid <= 1'b0;
            done         <= 1'b0;

        end else begin

            // Default pulse signals
            output_valid <= 1'b0;
            done         <= 1'b0;

            // START begins a new 128-bit transaction
            if (start) begin

                accumulator  <= 8'd0;
                output_shift <= 8'd0;

                bit_index    <= 7'd0;
                output_count <= 4'd0;

                busy         <= 1'b1;
                output_phase <= 1'b0;

                serial_out   <= 1'b0;

            end

            // Input phase: receive 128 serial bits
            else if (busy && !output_phase) begin

                // Count incoming ones
                accumulator <= accumulator + {{7{1'b0}}, serial_in};

                // Check whether this is the 128th bit
                if (bit_index == 7'd127) begin

                    // Save final population count
                    output_shift <= accumulator + {{7{1'b0}}, serial_in};

                    // Switch to output phase
                    output_phase <= 1'b1;

                    // Eight output bits
                    output_count <= 4'd8;

                end else begin

                    bit_index <= bit_index + 1'b1;

                end

            end

            // Output phase: transmit 8 result bits
            else if (busy && output_phase) begin

                // Send least-significant bit first
                serial_out <= output_shift[0];

                // Shift result right
                output_shift <= {1'b0, output_shift[7:1]};

                // Output bit is valid
                output_valid <= 1'b1;

                if (output_count == 4'd1) begin

                    // All 8 result bits transmitted
                    output_count <= 4'd0;

                    output_phase <= 1'b0;
                    busy         <= 1'b0;

                    done         <= 1'b1;

                end else begin

                    output_count <= output_count - 1'b1;

                end

            end

        end
    end

    // Serial output on dedicated output pin 0
    assign uo_out = {7'b0000000, serial_out};

    // Status outputs:
    // uio_out[2] = OUTPUT_VALID
    // uio_out[3] = BUSY
    // uio_out[4] = DONE

    assign uio_out = {
        3'b000,
        done,
        busy,
        output_valid,
        2'b00
    };

    // GPIO output enables:
    // uio_out[2], uio_out[3], uio_out[4]

    assign uio_oe = 8'b00011100;

    // Unused inputs
    wire _unused = &{
        ena,
        ui_in[7:1],
        uio_in[7:2],
        uio_in[0],
        1'b0
    };

endmodule

`default_nettype wire
