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

    repeat (8) @(negedge clk);     // let the program run

    // TODO: check_reg for x1 to x5
    $display("done, %0d errors", errors);
    $finish;
  end
endmodule