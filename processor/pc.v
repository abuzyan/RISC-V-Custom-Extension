`timescale 1ns/1ps

module pc (
    input  wire        clk,
    input  wire        rst,
    input  wire        halt,
    input  wire [31:0] pc_next,
    output reg  [31:0] pc_out
);
    always @(posedge clk or posedge rst) begin
        if (rst)
            pc_out <= 32'd0;
        else if (!halt)
            pc_out <= pc_next;
    end
endmodule