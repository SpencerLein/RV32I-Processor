module rv32i_top(
    input logic clk, reset
);
    logic [31:0] pc_out, pc_next, pc_plus4, pc_target;
    logic [31:0] inst, imm, rs1_data, rs2_data;
    logic [31:0] alu_b, alu_y, mem_data, wb_data;
    logic        reg_write, mem_write, alu_src, mem_to_reg;
    logic        branch, jal, jalr, link, taken, lui, auipc, halt;
    logic [3:0]  alu_op;

    // fetch
    pc   u_pc(.clk(clk), .reset(reset), .pc_next(pc_next), .pc_out(pc_out));
    
    imem u_imem(.addr(pc_out), .inst(inst));

    // decode
    decoder u_decoder(.inst(inst), .reg_write(reg_write), .mem_write(mem_write),
                      .alu_src(alu_src), .mem_to_reg(mem_to_reg),
                      .branch(branch), .jal(jal), .jalr(jalr), .link(link), .lui(lui), .auipc(auipc), .halt(halt),
                      .alu_op(alu_op));
    
    immgen  u_immgen(.inst(inst), .imm(imm));
    
    regfile u_rf(.clk(clk), .reg_write(reg_write),
                 .rs1(inst[19:15]), .rs2(inst[24:20]), .rd(inst[11:7]),
                 .write_data(wb_data), .rs1_data(rs1_data), .rs2_data(rs2_data));

    // execute
    assign alu_b = alu_src ? imm : rs2_data;
    alu      u_alu(.a(rs1_data), .b(alu_b), .op(alu_op), .y(alu_y));
    branch_u u_branch(.a(rs1_data), .b(rs2_data), .funct3(inst[14:12]),
                      .branch(branch), .taken(taken));

    // memory
    dmem u_dmem(.clk(clk), .mem_write(mem_write), .funct3(inst[14:12]), .addr(alu_y),
                .write_data(rs2_data), .read_data(mem_data));

    // next PC
    assign pc_plus4 = pc_out + 32'd4;
    assign pc_target = pc_out + imm;

    always_comb begin
        if (jalr)              pc_next = {alu_y[31:1], 1'b0}; // rs1 + imm, bit 0 cleared
        else if (jal || taken) pc_next = pc_target;        // PC-relative
        else if (halt)         pc_next = pc_out;
        else                   pc_next = pc_plus4;
    end

    // write back
    always_comb begin
        if (link)            wb_data = pc_plus4;   // jal/jalr save the return address
        else if (mem_to_reg) wb_data = mem_data;   // load
        else if (lui)        wb_data = imm;
        else if (auipc)      wb_data = pc_target;
        else                 wb_data = alu_y;
    end
endmodule