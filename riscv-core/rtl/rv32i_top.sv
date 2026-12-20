module rv32i_top(
    input logic clk, reset
);
    logic [31:0] pc_out, inst, imm, rs1_data, rs2_data;
    logic [31:0] alu_b, alu_y, mem_data, wb_data;
    logic        reg_write, mem_write, alu_src, mem_to_reg;
    logic [3:0] alu_op;

    //instantiation of all 7 rtl files 
    alu u_alu(.a(rs1_data), .b(alu_b), .op(alu_op), .y(alu_y));

    decoder u_decoder(.inst(inst), .reg_write(reg_write), .mem_write(mem_write), .alu_src(alu_src), .mem_to_reg(mem_to_reg), .alu_op(alu_op));

    dmem u_dmem(.clk(clk), .mem_write(mem_write), .addr(alu_y), .write_data(rs2_data), .read_data(mem_data));

    imem u_imem(.addr(pc_out), .inst(inst));

    immgen u_immgen_1(.inst(inst), .imm(imm));

    pc u_pc(.clk(clk), .reset(reset), .pc_out(pc_out));

    regfile u_rf(.clk(clk), .reg_write(reg_write), .rs1(inst[19:15]), .rs2(inst[24:20]), .rd(inst[11:7]), .write_data(wb_data), .rs1_data(rs1_data), .rs2_data(rs2_data));

    //assign alu_b = alu src ? imm : rs2_data
    assign alu_b = alu_src ? imm : rs2_data;

    //assign wb_data = mem_to_reg ? mem_data : alu_y;
    assign wb_data = mem_to_reg ? mem_data : alu_y;
endmodule