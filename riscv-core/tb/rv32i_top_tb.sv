module rv32i_top_tb();
  logic clk, reset;
  int errors = 0;

  rv32i_top dut (.clk(clk), .reset(reset));

  initial clk = 0;
  always #5 clk = ~clk;

  task check_reg(input int n, input logic [31:0] expected);
    if (dut.u_rf.regs[n] !== expected) begin
      $display("FAIL x%0d: got=%h expected=%h", n, dut.u_rf.regs[n], expected);
      errors++;
    end
  endtask

  initial begin
    $dumpfile("rv32i_top.vcd");
    $dumpvars(0, rv32i_top_tb);

    reset = 1;
    @(negedge clk);
    @(negedge clk);
    reset = 0;

    repeat (20) @(negedge clk);     // let the program run past ebreak if halt is broken

    check_reg(1, 32'd5);     // addi x1, x0, 5
    check_reg(2, 32'd7);     // addi x2, x0, 7
    check_reg(3, 32'd12);    // add  x3, x1, x2
    check_reg(4, 32'd12);    // sw x3, 0(x0) then lw x4, 0(x0)
    check_reg(5, 32'd7);     // sub  x5, x4, x1

    // the core must stop at ebreak (address 0x1C)
    if (dut.halt !== 1'b1 || dut.pc_out !== 32'h1C) begin
      $display("FAIL halt: halt=%b pc=%h expected halt=1 pc=0000001c", dut.halt, dut.pc_out);
      errors++;
    end

    // the instruction after ebreak must not run
    if (dut.u_rf.regs[6] === 32'd99) begin
      $display("FAIL x6: instruction after ebreak ran");
      errors++;
    end

    if (errors == 0) $display("PASS");
    else             $display("FAIL: %0d errors", errors);
    $finish;
  end
endmodule