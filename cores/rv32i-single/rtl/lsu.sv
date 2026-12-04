module lsu
    import rv32i_pkg::*;
(
    input logic[31:0] addr, store_data,
    input logic[2:0] funct3,
    input logic mem_write,
    output logic[31:0] dmem_addr, dmem_wdata,
    output logic[3:0] dmem_wstrb,
    input logic[31:0] dmem_rdata,
    output logic[31:0] load_data
);

    logic[1:0] offset;
    /* verilator lint_off UNUSEDSIGNAL */
    logic[31:0] shifted;
    /* verilator lint_on UNUSEDSIGNAL */

    assign offset = addr[1:0];
    assign dmem_addr = {addr[31:2], 2'b00};

    always_comb begin

        case (funct3[1:0])

            2'b00: begin

                dmem_wdata = {4{store_data[7:0]}};
                dmem_wstrb = 4'b0001 << offset;
            end

            2'b01: begin

                dmem_wdata = {2{store_data[15:0]}};
                dmem_wstrb = 4'b0011 << offset;
            end

            default: begin

                dmem_wdata = store_data;
                dmem_wstrb = 4'b1111;
            end
        endcase

        if(!mem_write) dmem_wstrb = 4'b0000;
    end

    assign shifted = dmem_rdata >> {offset, 3'b000};

    always_comb begin
        
        case (funct3)

            3'b000: load_data = {{24{shifted[7]}}, shifted[7:0]};
            3'b001: load_data = {{16{shifted[15]}}, shifted[15:0]};
            3'b100: load_data = {24'b0, shifted[7:0]};
            3'b101: load_data = {16'b0, shifted[15:0]};
            default: load_data = dmem_rdata;
        endcase
    end
endmodule
