module imm_gen
    import rv32i_pkg::*;
(
    /* verilator lint_off UNUSEDSIGNAL */
    input logic[31:0] instr,
    input logic[2:0] imm_type,
    output logic[31:0] imm
);
    always_comb begin

        imm = 32'b0;
        case (imm_type)

            IMM_I: imm = {{21{instr[31]}}, instr[30:20]};
            IMM_S: imm = {{21{instr[31]}}, instr[30:25], instr[11:7]};
            IMM_B: imm = {{20{instr[31]}}, instr[7], instr[30:25], instr[11:8], 1'b0};
            IMM_U: imm = {instr[31:12], 12'b0};
            IMM_J: imm = {{12{instr[31]}}, instr[19:12], instr[20], instr[30:25], instr[24:21], 1'b0};
            default: imm = 32'b0;
        endcase
    end
endmodule
