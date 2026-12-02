`timescale 1ns/1ps

module control_unit #(
    parameter ENABLE_BITMANIP = 1
) (
    input  wire [6:0] opcode,
    input  wire [2:0] funct3,
    input  wire [6:0] funct7,
    input  wire [4:0] rs2,
    output reg        reg_write,
    output reg        mem_write,
    output reg        alu_a_sel, // 0: rs1, 1: PC (AUIPC)
    output reg        alu_b_sel, // 0: rs2, 1: imm
    output reg        branch,
    output reg        jal,
    output reg        jalr,
    output reg  [1:0] wb_sel,    // 00: ALU, 01: MEM, 10: PC+4, 11: BITMANIP
    output reg  [3:0] alu_ctrl
);
    always @(*) begin
        reg_write = 1'b0;
        mem_write = 1'b0;
        alu_a_sel = 1'b0;
        alu_b_sel = 1'b0;
        branch    = 1'b0;
        jal       = 1'b0;
        jalr      = 1'b0;
        wb_sel    = 2'b00;
        alu_ctrl  = 4'b0000;

        case (opcode)
            // R-type ALU
            7'b0110011: begin
                reg_write = 1'b1;
                case (funct3)
                    3'b000: alu_ctrl = funct7[5] ? 4'b0001 : 4'b0000; // SUB / ADD
                    3'b001: alu_ctrl = 4'b0010;                       // SLL
                    3'b010: alu_ctrl = 4'b0011;                       // SLT
                    3'b011: alu_ctrl = 4'b0100;                       // SLTU
                    3'b100: alu_ctrl = 4'b0101;                       // XOR
                    3'b101: alu_ctrl = funct7[5] ? 4'b0111 : 4'b0110; // SRA / SRL
                    3'b110: alu_ctrl = 4'b1000;                       // OR
                    3'b111: alu_ctrl = 4'b1001;                       // AND
                endcase
            end

            // I-type ALU
            7'b0010011: begin
                reg_write = 1'b1;
                alu_b_sel = 1'b1;
                case (funct3)
                    3'b000: alu_ctrl = 4'b0000;                       // ADDI
                    3'b001: alu_ctrl = 4'b0010;                       // SLLI
                    3'b010: alu_ctrl = 4'b0011;                       // SLTI
                    3'b011: alu_ctrl = 4'b0100;                       // SLTIU
                    3'b100: alu_ctrl = 4'b0101;                       // XORI
                    3'b101: alu_ctrl = funct7[5] ? 4'b0111 : 4'b0110; // SRAI / SRLI
                    3'b110: alu_ctrl = 4'b1000;                       // ORI
                    3'b111: alu_ctrl = 4'b1001;                       // ANDI
                endcase
            end

            // LW
            7'b0000011: begin
                reg_write = 1'b1;
                alu_b_sel = 1'b1;
                wb_sel    = 2'b01;
                alu_ctrl  = 4'b0000;
            end

            // SW
            7'b0100011: begin
                mem_write = 1'b1;
                alu_b_sel = 1'b1;
                alu_ctrl  = 4'b0000;
            end

            // Branch
            7'b1100011: begin
                branch = 1'b1;
            end

            // LUI
            7'b0110111: begin
                reg_write = 1'b1;
                alu_b_sel = 1'b1;
                alu_ctrl  = 4'b1010;
            end

            // AUIPC
            7'b0010111: begin
                reg_write = 1'b1;
                alu_a_sel = 1'b1;
                alu_b_sel = 1'b1;
                alu_ctrl  = 4'b0000;
            end

            // JAL
            7'b1101111: begin
                reg_write = 1'b1;
                jal       = 1'b1;
                wb_sel    = 2'b10;
            end

            // JALR
            7'b1100111: begin
                reg_write = 1'b1;
                jalr      = 1'b1;
                wb_sel    = 2'b10;
            end

            // CUSTOM-0: PCNT (000), CLZ (001), CTZ (010)
            7'b0001011: begin
                if (ENABLE_BITMANIP && (funct7 == 7'b0000000) &&
                    (rs2 == 5'b00000) && (funct3 <= 3'b010)) begin
                    reg_write = 1'b1;
                    wb_sel    = 2'b11;
                end
            end

            default: ;
        endcase
    end
endmodule