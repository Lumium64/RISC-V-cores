module decoder
    import rv32i_pkg::*;
(
    /* verilator lint_off UNUSEDSIGNAL */
    input logic[31:0] instr,
    /* verilator lint_on UNUSEDSIGNAL */
    output logic[4:0] rs1, rs2, rd,
    output logic[2:0] funct3,
    output logic reg_write,
    output logic[1:0] alu_a_sel,
    output logic alu_b_sel,
    output logic[3:0] alu_op,
    output logic[2:0] imm_type,
    output logic mem_read, mem_write,
    output logic[1:0] wb_sel,
    output logic branch, jal, jalr,
    output logic illegal
);

    logic[6:0] opcode;

    assign opcode = instr[6:0];
    assign rd = instr[11:7];
    assign funct3 = instr[14:12];
    assign rs1 = instr[19:15];
    assign rs2 = instr[24:20];

    always_comb begin

        reg_write = 1'b0;
        alu_a_sel = A_RS1;
        alu_b_sel = B_RS2;
        alu_op = ALU_ADD;
        imm_type = IMM_I;
        mem_read = 1'b0;
        mem_write = 1'b0;
        wb_sel = WB_ALU;
        branch = 1'b0;
        jal = 1'b0;
        jalr = 1'b0;
        illegal = 1'b0;

        case (opcode)

            OPC_OP: begin

                reg_write = 1'b1;
                alu_op = {instr[30], funct3};
            end

            OPC_OP_IMM: begin

                reg_write = 1'b1;
                alu_b_sel = B_IMM;
                imm_type = IMM_I;
                alu_op = {(funct3==3'b101) & instr[30], funct3};
            end

            OPC_LOAD: begin

                reg_write = 1'b1;
                alu_b_sel = B_IMM;
                imm_type = IMM_I;
                mem_read = 1'b1;
                wb_sel = WB_MEM;
            end
            
            OPC_STORE: begin

                alu_b_sel = B_IMM;
                imm_type = IMM_S;
                mem_write = 1'b1;
            end

            OPC_BRANCH: begin

                imm_type = IMM_B;
                branch = 1'b1;
            end

            OPC_JAL: begin

                reg_write = 1'b1;
                imm_type = IMM_J;
                wb_sel = WB_PC4;
                jal = 1'b1;
            end

            OPC_JALR: begin

                reg_write = 1'b1;
                alu_b_sel = B_IMM;
                imm_type = IMM_I;
                wb_sel = WB_PC4;
                jalr = 1'b1;
            end

            OPC_LUI: begin

                reg_write = 1'b1;
                alu_a_sel = A_ZERO;
                alu_b_sel = B_IMM;
                imm_type = IMM_U;
            end

            OPC_AUIPC: begin

                reg_write = 1'b1;
                alu_a_sel = A_PC;
                alu_b_sel = B_IMM;
                imm_type = IMM_U;
            end

            OPC_MISC_MEM: ;

            OPC_SYSTEM: ;
            
            default: illegal = 1'b1;
        endcase
    end
endmodule
