`timescale 1ns/1ps

module hrng_tb;

    // ============================================================
    // Clock and Reset
    // ============================================================

    reg clk;
    reg reset;
    reg enable;

    // ============================================================
    // HRNG Outputs
    // ============================================================

    wire [7:0] random_data;
    wire       random_valid;

    integer sample_count;

    // ============================================================
    // Device Under Test
    // ============================================================

    hrng DUT (
        .clk          (clk),
        .reset        (reset),
        .enable       (enable),
        .random_data  (random_data),
        .random_valid (random_valid)
    );

    // ============================================================
    // Clock Generation
    // 10 ns clock period
    // ============================================================

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // ============================================================
    // Main Test
    // ============================================================

    initial begin

        sample_count = 0;

        reset  = 1'b1;
        enable = 1'b0;

        $display("");
        $display("================================================");
        $display("       HARDWARE RANDOM NUMBER GENERATOR");
        $display("                 TESTBENCH");
        $display("================================================");
        $display("");

        // ========================================================
        // RESET
        // ========================================================

        #20;

        reset = 1'b0;

        $display("-----------------------------------------------");
        $display("RESET TEST");
        $display("-----------------------------------------------");

        #10;

        if (random_valid == 1'b0) begin
            $display("RESET TEST : PASS");
        end
        else begin
            $display("RESET TEST : FAIL");
        end

        // ========================================================
        // ENABLE HRNG
        // ========================================================

        enable = 1'b1;

        $display("");
        $display("-----------------------------------------------");
        $display("RANDOM NUMBER GENERATION");
        $display("-----------------------------------------------");

        // ========================================================
        // Collect 10 random samples
        // ========================================================

        while (sample_count < 10) begin

            @(posedge clk);

            #1;

            if (random_valid) begin

                sample_count = sample_count + 1;

                $display(
                    "Random Sample %0d = %02h (%0d)",
                    sample_count,
                    random_data,
                    random_data
                );

            end

        end

        // ========================================================
        // Disable HRNG
        // ========================================================

        @(negedge clk);

        enable = 1'b0;

        $display("");
        $display("-----------------------------------------------");
        $display("ENABLE/DISABLE TEST");
        $display("-----------------------------------------------");

        @(posedge clk);

        #1;

        if (random_valid == 1'b0) begin
            $display("DISABLE TEST : PASS");
        end
        else begin
            $display("DISABLE TEST : FAIL");
        end

        // ========================================================
        // Final Result
        // ========================================================

        #20;

        $display("");
        $display("================================================");
        $display("       HRNG SIMULATION COMPLETED");
        $display("       %0d RANDOM SAMPLES GENERATED", sample_count);
        $display("================================================");
        $display("");

        $finish;

    end

    // ============================================================
    // VCD Waveform Generation
    // ============================================================

    initial begin

        $dumpfile("hrng_waveform.vcd");
        $dumpvars(0, hrng_tb);

    end

endmodule