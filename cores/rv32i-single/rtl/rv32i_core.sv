module rv32i_core
    import rv32i_pkg::*;
#(
    parameter logic[31:0] RESET_PC = 32'h0000_0000
)
(
    input logic clk, rst_n,
    output logic[31:0] imem_addr,
    input logic[31:0] imem_rdata,
    output logic[31:0] dmem_addr, dmem_wdata,
    output logic[3:0] dmem_wstrb,
    input logic[31:0] dmem_rdata
);
    
    // =================================================================
    // 0. 前の区画へ戻る信号
    // =================================================================
    logic[31:0] pc_next;
    logic[31:0] wb_data;

    // =================================================================
    // 1. IF：命令フェッチ
    // =================================================================
    logic [31:0] pc, pc_plus4;
    logic [31:0] instr;

    assign imem_addr = pc;
    assign pc_plus4 = pc + 32'd4;
    assign instr = imem_rdata;

    always_ff @(posedge clk, negedge rst_n) begin

        if(!rst_n) pc <= RESET_PC;
        else pc <= pc_next;
    end

    // =================================================================
    // 2. ID：デコード
    // =================================================================
    logic[4:0] rs1, rs2, rd;
    logic[2:0] funct3;
    logic reg_write;
    logic[1:0] alu_a_sel;
    logic alu_b_sel;
    logic[3:0] alu_op;
    logic[2:0] imm_type;
    /* verilator lint_off UNUSEDSIGNAL */
    logic mem_read;
    /* verilator lint_on UNUSEDSIGNAL */
    logic mem_write;
    logic[1:0] wb_sel;
    logic branch, jal, jalr;
    /* verilator lint_off UNUSEDSIGNAL */
    logic illegal;
    /* verilator lint_on UNUSEDSIGNAL */

    decoder u_dec(.instr, .rs1, .rs2, .rd, .funct3, .reg_write, .alu_a_sel, .alu_b_sel, .alu_op, .imm_type, .mem_read, .mem_write, .wb_sel, .branch, .jal, .jalr, .illegal);

    logic[31:0] rs1_data, rs2_data;

    regfile u_rf(.clk, .we(reg_write), .rs1, .rs2, .rd, .wd(wb_data), .rd1(rs1_data), .rd2(rs2_data));

    logic[31:0] imm;

    imm_gen u_imm (.instr, .imm_type, .imm);

    // =================================================================
    // 3. EX：実行
    // =================================================================
    logic [31:0] alu_a, alu_b, alu_y;

    always_comb begin

        case (alu_a_sel)

            A_PC: alu_a = pc;
            A_ZERO: alu_a = 32'b0;
            default: alu_a = rs1_data;
        endcase
    end

    always_comb begin

        case (alu_b_sel)
        
            B_IMM: alu_b = imm; 
            default: alu_b = rs2_data;
        endcase
    end

    alu u_alu(.a(alu_a), .b(alu_b), .op(alu_op), .y(alu_y));

    logic br_taken;

    branch_unit u_br (.a(rs1_data), .b(rs2_data), .funct3, .taken(br_taken));

    logic [31:0] pc_target;

    assign pc_target = pc + imm;

    always_comb begin

        if(jalr) pc_next = {alu_y[31:1], 1'b0};
        else if (jal || (branch && br_taken)) pc_next = pc_target;
        else pc_next = pc_plus4;
    end

    // =================================================================
    // 4. MEM：メモリアクセス
    // =================================================================
    logic[31:0] load_data;

    lsu u_lsu(.addr(alu_y), .store_data(rs2_data), .funct3, .mem_write, .dmem_addr, .dmem_wdata, .dmem_wstrb, .dmem_rdata, .load_data);

    // =================================================================
    // 5. WB：書き戻し
    // =================================================================
    always_comb begin

        case (wb_sel)

            WB_MEM: wb_data = load_data;
            WB_PC4: wb_data = pc_plus4;
            default: wb_data = alu_y;
        endcase
    end
endmodule
