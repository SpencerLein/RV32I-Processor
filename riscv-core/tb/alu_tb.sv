module alu_tb;

    logic [31:0] a, b, y;
    logic [3:0] op;
    int errors = 0;

    alu dut (.a(a), .b(b), .op(op), .y(y));

    task check(input logic[31:0] expected);
        #1;
        if (y !== expected) begin
            $display("FAIL op=%0d a=%h b=%h got=%h expected=%h",
            op, a, b, y, expected);
            errors++;
        end
    endtask

    initial begin
        //dumpfiles
        //waveforms for GTKWave
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);

        op = 0; a = 10; b = 3; check(13);
        op = 1; a = 10; b = 3; check(7);
        op = 1; a = 0; b = 1; check(32'hFFFF_FFFF);

        // logic
        op = 2; a = 32'hF0F0_1234; b = 32'h0FF0_FFFF; check(32'h00F0_1234); // AND
        op = 3; a = 32'hF0F0_1234; b = 32'h0FF0_FFFF; check(32'hFFF0_FFFF); // OR
        op = 4; a = 32'hF0F0_1234; b = 32'h0FF0_FFFF; check(32'hFF00_EDCB); // XOR

        // shifts
        op = 5; a = 32'h0000_0001; b = 31;     check(32'h8000_0000); // SLL by the maximum
        op = 5; a = 32'h0000_0001; b = 32'd33; check(32'h0000_0002); // only b[4:0] counts: 33 -> 1
        op = 6; a = 32'h8000_0000; b = 4;      check(32'h0800_0000); // SRL fills with 0
        op = 7; a = 32'h8000_0000; b = 4;      check(32'hF800_0000); // SRA fills with the sign bit
        op = 7; a = 32'h4000_0000; b = 4;      check(32'h0400_0000); // SRA on a positive number

        // compares
        op = 8; a = 32'hFFFF_FFFF; b = 1;      check(1); // SLT:  -1 < 1
        op = 9; a = 32'hFFFF_FFFF; b = 1;      check(0); // SLTU: 4294967295 < 1 is false
        op = 8; a = 1; b = 32'hFFFF_FFFF;      check(0); // SLT:  1 < -1 is false
        op = 9; a = 1; b = 32'hFFFF_FFFF;      check(1); // SLTU: 1 < 4294967295
        op = 8; a = 32'h8000_0000; b = 32'h7FFF_FFFF; check(1); // SLT: most negative < most positive
        op = 8; a = 5; b = 5;                  check(0); // equal is not less-than

        // add wraps around
        op = 0; a = 32'hFFFF_FFFF; b = 1;      check(0);

        $display("done, %0d errors", errors);
    end
endmodule