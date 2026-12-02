`timescale 1ns/1ps

module custom_bitmanip (
    input  wire [31:0] data_in,
    input  wire [2:0]  funct3,
    output reg  [31:0] result
);

    // =========================================================================
    // 1. PCNT: 5-level balanced parallel adder tree (O(log N) depth)
    // =========================================================================
    wire [1:0] s1 [0:15];
    wire [2:0] s2 [0:7];
    wire [3:0] s3 [0:3];
    wire [4:0] s4 [0:1];
    wire [5:0] pcnt_out;

    genvar k;
    generate
        for (k = 0; k < 16; k = k + 1) begin : gen_s1
            assign s1[k] = {1'b0, data_in[2*k]} + {1'b0, data_in[2*k + 1]};
        end
        for (k = 0; k < 8; k = k + 1) begin : gen_s2
            assign s2[k] = {1'b0, s1[2*k]} + {1'b0, s1[2*k + 1]};
        end
        for (k = 0; k < 4; k = k + 1) begin : gen_s3
            assign s3[k] = {1'b0, s2[2*k]} + {1'b0, s2[2*k + 1]};
        end
        for (k = 0; k < 2; k = k + 1) begin : gen_s4
            assign s4[k] = {1'b0, s3[2*k]} + {1'b0, s3[2*k + 1]};
        end
    endgenerate

    assign pcnt_out = {1'b0, s4[0]} + {1'b0, s4[1]};

    // =========================================================================
    // 2. CLZ & CTZ: Shared 5-stage binary-search leading-zero counter
    //    CTZ(x) == CLZ(bit_reverse(x)) -> zero-gate wire reversal
    // =========================================================================
    wire [31:0] rev_data;
    generate
        for (k = 0; k < 32; k = k + 1) begin : gen_rev
            assign rev_data[k] = data_in[31 - k];
        end
    endgenerate

    // Select reversed word for CTZ (funct3 == 3'b010), normal word for CLZ
    wire [31:0] lzc_in = (funct3 == 3'b010) ? rev_data : data_in;

    wire [4:0]  lzc_val;
    wire [15:0] lzc_s16;
    wire [7:0]  lzc_s8;
    wire [3:0]  lzc_s4;
    wire [1:0]  lzc_s2;

    assign lzc_val[4] = ~(|lzc_in[31:16]);
    assign lzc_s16    = lzc_val[4] ? lzc_in[15:0] : lzc_in[31:16];

    assign lzc_val[3] = ~(|lzc_s16[15:8]);
    assign lzc_s8     = lzc_val[3] ? lzc_s16[7:0] : lzc_s16[15:8];

    assign lzc_val[2] = ~(|lzc_s8[7:4]);
    assign lzc_s4     = lzc_val[2] ? lzc_s8[3:0]  : lzc_s8[7:4];

    assign lzc_val[1] = ~(|lzc_s4[3:2]);
    assign lzc_s2     = lzc_val[1] ? lzc_s4[1:0]  : lzc_s4[3:2];

    assign lzc_val[0] = ~lzc_s2[1];

    wire [5:0] lzc_out = (lzc_in == 32'd0) ? 6'd32 : {1'b0, lzc_val};

    // =========================================================================
    // 3. Output multiplexer
    // =========================================================================
    always @(*) begin
        case (funct3)
            3'b000:  result = {26'd0, pcnt_out}; // PCNT
            3'b001:  result = {26'd0, lzc_out};  // CLZ
            3'b010:  result = {26'd0, lzc_out};  // CTZ
            default: result = 32'd0;
        endcase
    end

endmodule
