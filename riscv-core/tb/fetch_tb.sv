module fetch_tb();

logic clk, reset;
logic [31:0] pc_next, pc_out, inst;

int errors = 0;

pc dut( .clk(clk), .reset(reset), .pc_next(pc_next), .pc_out(pc_out));
imem u_imem(.addr(pc_out), .inst(inst));

assign pc_next = pc_out + 32'd4;

initial clk = 0;
always #5 clk = ~clk;

task check(input logic [31:0] x_pc, input logic [31:0] x_instr);
    if(pc_out !== x_pc || inst !== x_instr) begin
        $display("FAIL, pc_out=%h, expected=%h, inst=%h, expected=%h", pc_out, x_pc, inst, x_instr);
        errors++;
    end 
endtask

//after each edge check that pc_out is 0, 4, 8, 12 and inst is matching line of hex file
initial begin
    $dumpfile("imem.vcd");
    $dumpvars(0, fetch_tb);

    reset = 1'b1; 
    @(negedge clk);
    @(negedge clk);
    reset = 1'b0;

    check(32'd0, 32'h00500093);
    @(negedge clk);
    check(32'd4, 32'h00700113);
    @(negedge clk);
    check(32'd8, 32'h002081B3);
    @(negedge clk);
    check(32'd12, 32'h00302023);
    @(negedge clk);
    

    $display("done, %0d errors", errors);
    $finish;
end

endmodule