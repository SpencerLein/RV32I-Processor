module immgen_tb;
    logic [31:0] inst;
    logic [31:0] imm;

    int errors = 0;

    immgen dut(.inst(inst), .imm(imm));
    //task: i compared to expected, if imm !== exp display
    task check(input logic [31:0] i, input logic [31:0] expected);
        inst = i; 
        #1;
        if(imm !== expected) begin
            $display("FAIL inst =%h, got=%h, expected=%h", i, imm, expected);
            errors++;
        end
    endtask
    //initial begin checks
    initial begin
        check(32'hFFF00093, 32'hFFFFFFFF);  // addi x1, x0, -1
        check(32'h0080A283, 32'h00000008);  // lw x5, 8(x1)
        check(32'h0050A423, 32'h00000008);  // sw x5, 8(x1)
        check(32'h00000463, 32'h00000008);  // beq x0, x0, +8
        check(32'h123450B7, 32'h12345000);  // lui x1, 0x12345
        check(32'h0080006F, 32'h00000008);  // jal x0, +8
        
        //negative cases
        check(32'hFF80A283, 32'hFFFFFFF8);  // lw  x5, -8(x1)      I-type, negative
        check(32'hFE50AC23, 32'hFFFFFFF8);  // sw  x5, -8(x1)      S-type, negative
        check(32'hFE000CE3, 32'hFFFFFFF8);  // beq x0, x0, -8      B-type, negative
        check(32'hFF9FF06F, 32'hFFFFFFF8);  // jal x0, -8          J-type, negative
        check(32'hFFFFF0B7, 32'hFFFFF000);  // lui x1, 0xFFFFF     U-type, top bit set
        check(32'h12345097, 32'h12345000);  // auipc x1, 0x12345   the other U-type opcode
        $display("done, %0d errors", errors);
        $finish;
  end
endmodule