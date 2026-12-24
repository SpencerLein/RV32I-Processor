module branch_tb();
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
    $dumpfile("branch.vcd");
    $dumpvars(0, branch_tb);

    reset = 1;
    repeat (2) @(negedge clk);
    reset = 0;
    repeat (80) @(negedge clk);

    check_reg(31, 32'd0);    // counts taken branches that wrongly fell through
    check_reg(30, 32'd6);    // counts not-taken branches that correctly fell through
    check_reg(5,  32'd0);    // loop counter ran down to 0
    check_reg(6,  32'd15);   // loop sum: 5+4+3+2+1
    check_reg(7,  32'h88);   // jal saved the return address
    check_reg(9,  32'd7);    // the function body ran
    check_reg(8,  32'd42);   // jalr returned to the caller

    if (errors == 0) $display("PASS");
    else             $display("FAIL: %0d errors", errors);
    $finish;
  end
endmodule