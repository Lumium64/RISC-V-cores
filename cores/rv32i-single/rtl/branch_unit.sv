module branch_unit
    import rv32i_pkg::*;
(
    input logic[31:0] a, b,
    input logic[2:0] funct3,
    output logic taken
);
    always_comb begin

        taken = 1'b0;

        case (funct3)

            3'b000: taken = (a == b); 
            3'b001: taken = (a != b); 
            3'b100: taken = ($signed(a) < $signed(b)); 
            3'b101: taken = ($signed(a) >= $signed(b)); 
            3'b110: taken = ($unsigned(a) < $unsigned(b)); 
            3'b111: taken = ($unsigned(a) >= $unsigned(b)); 
            default: taken = 1'b0;
        endcase
    end
endmodule
