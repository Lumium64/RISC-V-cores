module regfile (
    input logic clk, we,
    input logic[4:0] rs1, rs2, rd,
    input logic[31:0] wd,
    output logic[31:0] rd1, rd2
);
    logic[31:0] regs[0:31];

    always_ff @(posedge clk) begin

        if(we == 1'b1) regs[rd] <= wd;
    end

    always_comb begin

        rd1 = rs1==5'b0 ? 32'b0 : regs[rs1];
        rd2 = rs2==5'b0 ? 32'b0 : regs[rs2];
    end
endmodule
