`timescale 1ns/1ps

module rv32i_soc #(
    parameter ENABLE_BITMANIP = 1,
    parameter IMEM_FILE       = ""
) (
    input  wire clk,
    input  wire rst,
    output wire halt
);
    wire [31:0] imem_addr, imem_rdata;
    wire [31:0] dmem_addr, dmem_wdata, dmem_rdata;
    wire        dmem_we;

    reg [31:0] imem [0:255];
    reg [31:0] dmem [0:63];
    integer i;

    initial begin
        for (i = 0; i < 256; i = i + 1)
            imem[i] = 32'h0000_0013; // NOP
        for (i = 0; i < 64; i = i + 1)
            dmem[i] = 32'd0;
        if (IMEM_FILE != "")
            $readmemh(IMEM_FILE, imem);
    end

    assign imem_rdata = imem[imem_addr[9:2]];
    assign dmem_rdata = dmem[dmem_addr[7:2]];

    always @(posedge clk) begin
        if (dmem_we)
            dmem[dmem_addr[7:2]] <= dmem_wdata;
    end

    rv32i_core #(
        .ENABLE_BITMANIP (ENABLE_BITMANIP)
    ) u_core (
        .clk        (clk),
        .rst        (rst),
        .imem_addr  (imem_addr),
        .imem_rdata (imem_rdata),
        .dmem_addr  (dmem_addr),
        .dmem_wdata (dmem_wdata),
        .dmem_we    (dmem_we),
        .dmem_rdata (dmem_rdata),
        .halt       (halt)
    );
endmodule