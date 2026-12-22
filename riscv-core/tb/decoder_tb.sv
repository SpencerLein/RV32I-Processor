module decoder_tb;
  logic [31:0] inst;
  logic        reg_write, mem_write, alu_src, mem_to_reg;
  logic        branch, jal, jalr, link;
  logic [3:0]  alu_op;

  int errors = 0;

  decoder dut (.inst(inst), .reg_write(reg_write), .mem_write(mem_write),
               .alu_src(alu_src), .mem_to_reg(mem_to_reg), .branch(branch), .jal(jal), .jalr(jalr), .link(link), .alu_op(alu_op));

  task check(input logic [31:0] i,
             input logic rw, mw, as, m2r, br, j, jr, l,
             input logic [3:0] op);
    inst = i; #1;
    if (reg_write !== rw || mem_write !== mw || alu_src !== as ||
        mem_to_reg !== m2r || branch !== br || jal !== j || jalr !== jr || l !== link || alu_op !== op) begin
      $display("FAIL inst=%h", i);
      $display("  got:      rw=%b mw=%b as=%b m2r=%b br=%b j=%b jr=%b l=%b op=%0d",
               reg_write, mem_write, alu_src, mem_to_reg, branch, jal, jalr, link, alu_op);
      $display("  expected: rw=%b mw=%b as=%b m2r=%b br=%b j=%b jr=%b l=%b op=%0d",
               rw, mw, as, m2r, br, j, jr, l, op);
      errors++;
    end
  endtask

  initial begin
    $dumpfile("decoder.vcd");
    $dumpvars(0, decoder_tb);

    //inst          rw mw as m2r op
    check(32'h002081B3, 1, 0, 0, 0, 0, 0, 0, 0, 4'd0);   // add
    check(32'h402081B3, 1, 0, 0, 0, 0, 0, 0, 0, 4'd1);   // sub
    check(32'h0020F1B3, 1, 0, 0, 0, 0, 0, 0, 0, 4'd2);   // and
    check(32'h0020E1B3, 1, 0, 0, 0, 0, 0, 0, 0, 4'd3);   // or
    check(32'h00500093, 1, 0, 1, 0, 0, 0, 0, 0, 4'd0);   // addi x1, x0, 5
    check(32'h0080A283, 1, 0, 1, 1, 0, 0, 0, 0, 4'd0);   // lw
    check(32'h0050A423, 0, 1, 1, 0, 0, 0, 0, 0, 4'd0);   // sw
    check(32'h00000463, 0, 0, 0, 0, 1, 0, 0, 0, 4'd0);   // beq
    check(32'hFE009CE3, 0, 0, 0, 0, 1, 0, 0, 0, 4'd0);   // bne
    check(32'h0080006F, 1, 0, 0, 0, 0, 1, 0, 1, 4'd0);   // jal
    check(32'h00008067, 1, 0, 1, 0, 0, 0, 1, 1, 4'd0);   // jalr
    check(32'h00000000, 0, 0, 0, 0, 0, 0, 0, 0, 4'd0);   // unknown opcode: all off
  

    $display("done, %0d errors", errors);
    $finish;
  end
endmodule