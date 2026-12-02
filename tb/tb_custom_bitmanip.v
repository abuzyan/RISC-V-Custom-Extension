`timescale 1ns/1ps

module tb_custom_bitmanip;

    reg  [31:0] data_in;
    reg  [2:0]  funct3;
    wire [31:0] result;

    integer pass_cnt = 0;
    integer fail_cnt = 0;
    integer seed     = 32'h24BE_C002;
    integer k;
    reg [31:0] rand_val;

    custom_bitmanip uut (
        .data_in (data_in),
        .funct3  (funct3),
        .result  (result)
    );

    // Golden behavioral reference models
    function [31:0] ref_pcnt;
        input [31:0] val;
        integer i;
        begin
            ref_pcnt = 32'd0;
            for (i = 0; i < 32; i = i + 1)
                ref_pcnt = ref_pcnt + val[i];
        end
    endfunction

    function [31:0] ref_clz;
        input [31:0] val;
        integer i;
        reg hit;
        begin
            ref_clz = 32'd32;
            hit = 1'b0;
            for (i = 31; i >= 0; i = i - 1) begin
                if (val[i] && !hit) begin
                    ref_clz = 31 - i;
                    hit = 1'b1;
                end
            end
        end
    endfunction

    function [31:0] ref_ctz;
        input [31:0] val;
        integer i;
        reg hit;
        begin
            ref_ctz = 32'd32;
            hit = 1'b0;
            for (i = 0; i < 32; i = i + 1) begin
                if (val[i] && !hit) begin
                    ref_ctz = i;
                    hit = 1'b1;
                end
            end
        end
    endfunction

    task check;
        input [31:0] value;
        input [2:0]  op;
        input [31:0] expected;
        input        verbose;
        begin
            data_in = value;
            funct3  = op;
            #10;
            if (result === expected) begin
                pass_cnt = pass_cnt + 1;
                if (verbose)
                    $display("PASS | Input=0x%08h | funct3=%b | Result=%0d",
                             data_in, funct3, result);
            end else begin
                fail_cnt = fail_cnt + 1;
                $display("FAIL | Input=0x%08h | funct3=%b | Expected=%0d | Got=%0d",
                         data_in, funct3, expected, result);
            end
        end
    endtask

    task check_all_ops;
        input [31:0] value;
        input        verbose;
        begin
            check(value, 3'b000, ref_pcnt(value), verbose);
            check(value, 3'b001, ref_clz(value),  verbose);
            check(value, 3'b010, ref_ctz(value),  verbose);
        end
    endtask

    initial begin
        $dumpfile("results/custom_bitmanip.vcd");
        $dumpvars(0, tb_custom_bitmanip);

        $display("======================================================");
        $display("  RISC-V CUSTOM BIT-MANIPULATION VERIFICATION SUITE   ");
        $display("======================================================");

        // 1. Directed corner cases (printed verbosely)
        check_all_ops(32'h0000_0000, 1'b1);
        check_all_ops(32'h0000_0001, 1'b1);
        check_all_ops(32'h0000_000F, 1'b1);
        check_all_ops(32'h0000_0028, 1'b1); // 40
        check_all_ops(32'h0000_00FF, 1'b1); // 255
        check_all_ops(32'h8000_0000, 1'b1);
        check_all_ops(32'hFFFF_FFFF, 1'b1);
        check_all_ops(32'hAAAA_AAAA, 1'b1);
        check_all_ops(32'h5555_5555, 1'b1);

        // 2. Invalid funct3 default check
        check(32'hDEAD_BEEF, 3'b011, 32'd0, 1'b1);
        check(32'hDEAD_BEEF, 3'b111, 32'd0, 1'b1);

        // 3. Exhaustive walking-1 sweep across all 32 bit positions
        for (k = 0; k < 32; k = k + 1) begin
            check_all_ops(32'h0000_0001 << k, 1'b0);
        end

        // 4. 100 deterministic random inputs x 3 ops = 300 random checks
        for (k = 0; k < 100; k = k + 1) begin
            rand_val = $random(seed);
            check_all_ops(rand_val, 1'b0);
        end

        $display("======================================================");
        $display("  SUMMARY: %0d PASSED, %0d FAILED", pass_cnt, fail_cnt);
        $display("======================================================");

        if (fail_cnt != 0)
            $fatal(1, "Verification failed with %0d errors.", fail_cnt);

        $finish;
    end

endmodule
