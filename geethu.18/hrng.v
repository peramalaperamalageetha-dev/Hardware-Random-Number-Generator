`timescale 1ns/1ps

module hrng (
    input  wire       clk,
    input  wire       reset,
    input  wire       enable,

    output reg [7:0]  random_data,
    output reg        random_valid
);

    // ============================================================
    // Ring-Oscillator-Inspired Entropy Sources
    // ============================================================

    reg [7:0] oscillator1;
    reg [7:0] oscillator2;
    reg [7:0] oscillator3;

    // Sampling counter
    reg [3:0] sample_counter;

    // ============================================================
    // Pseudo entropy generation
    // ============================================================

    always @(posedge clk or posedge reset) begin

        if (reset) begin

            oscillator1  <= 8'hA5;
            oscillator2  <= 8'h3C;
            oscillator3  <= 8'hF1;

            sample_counter <= 4'd0;

            random_data  <= 8'd0;
            random_valid <= 1'b0;

        end

        else if (enable) begin

            // ----------------------------------------------------
            // Entropy source simulation
            // ----------------------------------------------------

            oscillator1 <= {
                oscillator1[6:0],
                oscillator1[7] ^ oscillator1[5] ^ oscillator1[4]
            };

            oscillator2 <= {
                oscillator2[6:0],
                oscillator2[7] ^ oscillator2[6] ^ oscillator2[4]
            };

            oscillator3 <= {
                oscillator3[6:0],
                oscillator3[7] ^ oscillator3[5] ^ oscillator3[3]
            };

            // ----------------------------------------------------
            // Sampling counter
            // ----------------------------------------------------

            if (sample_counter == 4'd9) begin

                sample_counter <= 4'd0;

                // ------------------------------------------------
                // Combine entropy sources
                // ------------------------------------------------

                random_data <=
                    oscillator1 ^
                    oscillator2 ^
                    oscillator3;

                random_valid <= 1'b1;

            end

            else begin

                sample_counter <= sample_counter + 1'b1;

                random_valid <= 1'b0;

            end

        end

        else begin

            random_valid <= 1'b0;

        end

    end

endmodule