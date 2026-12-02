`timescale 1ns/1ps

module tb_rv32i_benchmark;
    reg clk = 1'b0;
    reg rst = 1'b1;

    wire halt_cust;
    wire halt_sw;

    reg done_cust = 1'b0;
    reg done_sw   = 1'b0;

    integer cycles_cust = 0;
    integer cycles_sw   = 0;
    integer total_ticks = 0;

    reg [31:0] expected [0:23];
    reg [31:0] inputs   [0:7];

    integer idx, v, op;
    integer pass_cnt = 0;
    integer fail_cnt = 0;
    real speedup, reduction;

    always #5 clk = ~clk; // 100 MHz (10 ns period)

    rv32i_soc #(
        .ENABLE_BITMANIP (1),
        .IMEM_FILE       ("results/prog_custom.hex")
    ) u_custom (
        .clk  (clk),
        .rst  (rst),
        .halt (halt_cust)
    );

    rv32i_soc #(
        .ENABLE_BITMANIP (0),
        .IMEM_FILE       ("results/prog_sw.hex")
    ) u_sw (
        .clk  (clk),
        .rst  (rst),
        .halt (halt_sw)
    );

    always @(posedge clk) begin
        if (!rst) begin
            total_ticks <= total_ticks + 1;

            if (!done_cust) begin
                if (halt_cust)
                    done_cust <= 1'b1;
                else
                    cycles_cust <= cycles_cust + 1;
            end

            if (!done_sw) begin
                if (halt_sw)
                    done_sw <= 1'b1;
                else
                    cycles_sw <= cycles_sw + 1;
            end
        end
    end

    initial begin
        $dumpfile("results/rv32i_benchmark.vcd");
        $dumpvars(0, tb_rv32i_benchmark);

        $readmemh("results/expected_results.hex", expected);
        inputs[0] = 32'h0000_0000;
        inputs[1] = 32'h0000_0001;
        inputs[2] = 32'h0000_000F;
        inputs[3] = 32'h0000_0028;
        inputs[4] = 32'h0000_00FF;
        inputs[5] = 32'h8000_0000;
        inputs[6] = 32'hFFFF_FFFF;
        inputs[7] = 32'hAAAA_AAAA;

        #12;
        rst = 1'b0;

        wait ((done_cust && done_sw) || (total_ticks >= 5000));
        #10;

        if (!(done_cust && done_sw)) begin
            $fatal(1, "TIMEOUT: done_cust=%b done_sw=%b", done_cust, done_sw);
        end

        $display("===================================================================");
        $display("  RV32I PROCESSOR VERIFICATION: SOFTWARE vs CUSTOM BIT-MANIP ISA   ");
        $display("===================================================================");
        $display("  Input       | Op   | Expected | SW RV32I | Custom HW | Status");
        $display("--------------+------+----------+----------+-----------+-----------");

        for (v = 0; v < 8; v = v + 1) begin
            for (op = 0; op < 3; op = op + 1) begin
                idx = v * 3 + op;
                if (u_sw.dmem[idx] === expected[idx] &&
                    u_custom.dmem[idx] === expected[idx]) begin
                    pass_cnt = pass_cnt + 1;
                    $display("  0x%08h  | %s | %8d | %8d | %9d | PASS",
                             inputs[v],
                             (op == 0) ? "PCNT" : (op == 1) ? "CLZ " : "CTZ ",
                             expected[idx], u_sw.dmem[idx], u_custom.dmem[idx]);
                end else begin
                    fail_cnt = fail_cnt + 1;
                    $display("  0x%08h  | %s | %8d | %8d | %9d | FAIL",
                             inputs[v],
                             (op == 0) ? "PCNT" : (op == 1) ? "CLZ " : "CTZ ",
                             expected[idx], u_sw.dmem[idx], u_custom.dmem[idx]);
                end
            end
        end

        speedup   = (cycles_sw * 1.0) / (cycles_cust * 1.0);
        reduction = (1.0 - (cycles_cust * 1.0 / cycles_sw * 1.0)) * 100.0;

        $display("===================================================================");
        $display("  VERIFICATION SUMMARY : %0d PASSED, %0d FAILED", pass_cnt, fail_cnt);
        $display("  SW RV32I CYCLES      : %0d cycles", cycles_sw);
        $display("  CUSTOM ISA CYCLES    : %0d cycles", cycles_cust);
        $display("  END-TO-END SPEEDUP   : %0.2fx (%0.2f%% cycle reduction)",
                 speedup, reduction);
        $display("===================================================================");

        if (fail_cnt != 0)
            $fatal(1, "Benchmark verification failed with %0d mismatches.", fail_cnt);

        $finish;
    end
endmodule