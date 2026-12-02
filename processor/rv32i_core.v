`timescale 1ns/1ps

module rv32i_core #(
    parameter ENABLE_BITMANIP = 1
) (
    input  wire        clk,
    input  wire        rst,
    output wire [31:0] imem_addr,
    input  wire [31:0] imem_rdata,
    output wire [31:0] dmem_addr,
    output wire [31:0] dmem_wdata,
    output wire        dmem_we,
    input  wire [31:0] dmem_rdata,
    output wire        halt
);
    wire [31:0] pc_out, pc_next, pc_plus_4;
    wire [31:0] instr = imem_rdata;

    wire [6:0] opcode = instr[6:0];
    wire [4:0] rd     = instr[11:7];
    wire [2:0] funct3 = instr[14:12];
    wire [4:0] rs1    = instr[19:15];
    wire [4:0] rs2    = instr[24:20];
    wire [6:0] funct7 = instr[31:25];

    wire       reg_write, mem_write, alu_a_sel, alu_b_sel;
    wire       branch, jal, jalr;
    wire [1:0] wb_sel;
    wire [3:0] alu_ctrl;

    wire [31:0] imm, rd1, rd2, alu_result, bitmanip_result;
    reg  [31:0] wb_data;
    reg         branch_taken;

    // EBREAK halts cleanly for cycle-accurate benchmarking
    assign halt      = (instr == 32'h0010_0073);
    assign imem_addr = pc_out;
    assign pc_plus_4 = pc_out + 32'd4;

    pc u_pc (
        .clk     (clk),
        .rst     (rst),
        .halt    (halt),
        .pc_next (pc_next),
        .pc_out  (pc_out)
    );

    control_unit #(
        .ENABLE_BITMANIP (ENABLE_BITMANIP)
    ) u_ctrl (
        .opcode    (opcode),
        .funct3    (funct3),
        .funct7    (funct7),
        .rs2       (rs2),
        .reg_write (reg_write),
        .mem_write (mem_write),
        .alu_a_sel (alu_a_sel),
        .alu_b_sel (alu_b_sel),
        .branch    (branch),
        .jal       (jal),
        .jalr      (jalr),
        .wb_sel    (wb_sel),
        .alu_ctrl  (alu_ctrl)
    );

    imm_gen u_imm (
        .instr (instr),
        .imm   (imm)
    );

    reg_file u_rf (
        .clk       (clk),
        .rst       (rst),
        .reg_write (reg_write),
        .rs1       (rs1),
        .rs2       (rs2),
        .rd        (rd),
        .wd        (wb_data),
        .rd1       (rd1),
        .rd2       (rd2)
    );

    wire [31:0] alu_a = alu_a_sel ? pc_out : rd1;
    wire [31:0] alu_b = alu_b_sel ? imm    : rd2;

    alu u_alu (
        .a        (alu_a),
        .b        (alu_b),
        .alu_ctrl (alu_ctrl),
        .result   (alu_result)
    );

    generate
        if (ENABLE_BITMANIP) begin : gen_bitmanip
            custom_bitmanip u_bitmanip (
                .data_in (rd1),
                .funct3  (funct3),
                .result  (bitmanip_result)
            );
        end else begin : gen_no_bitmanip
            assign bitmanip_result = 32'd0;
        end
    endgenerate

    // Writeback multiplexer
    always @(*) begin
        case (wb_sel)
            2'b00:   wb_data = alu_result;
            2'b01:   wb_data = dmem_rdata;
            2'b10:   wb_data = pc_plus_4;
            2'b11:   wb_data = bitmanip_result;
            default: wb_data = 32'd0;
        endcase
    end

    // Branch comparator
    always @(*) begin
        case (funct3)
            3'b000:  branch_taken = (rd1 == rd2);                   // BEQ
            3'b001:  branch_taken = (rd1 != rd2);                   // BNE
            3'b100:  branch_taken = ($signed(rd1) <  $signed(rd2)); // BLT
            3'b101:  branch_taken = ($signed(rd1) >= $signed(rd2)); // BGE
            3'b110:  branch_taken = (rd1 <  rd2);                   // BLTU
            3'b111:  branch_taken = (rd1 >= rd2);                   // BGEU
            default: branch_taken = 1'b0;
        endcase
    end

    wire [31:0] branch_or_jal_target = pc_out + imm;
    wire [31:0] jalr_target          = (rd1 + imm) & 32'hFFFF_FFFE;

    assign pc_next = jalr                       ? jalr_target :
                     (jal || (branch && branch_taken)) ? branch_or_jal_target :
                     pc_plus_4;

    // Data memory interface
    assign dmem_addr  = alu_result;
    assign dmem_wdata = rd2;
    assign dmem_we    = mem_write;
endmodule