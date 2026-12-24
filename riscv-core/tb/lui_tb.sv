module lui_tb();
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
    reset = 1;
    repeat (2) @(negedge clk);
    reset = 0;
    repeat (10) @(negedge clk);

    check_reg(1, 32'h12345678);   // lui + addi
    check_reg(2, 32'h00000008);   // auipc x2, 0 at PC = 8
    check_reg(3, 32'h0000100C);   // auipc x3, 1 at PC = 0xC
    check_reg(4, 32'hFFFFF000);   // lui x4, 0xFFFFF

    if (errors == 0) $display("PASS");
    else             $display("FAIL: %0d errors", errors);
    $finish;
  end
endmodule