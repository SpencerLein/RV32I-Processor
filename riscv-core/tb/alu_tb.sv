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

        $display("done, %0d errors", errors);
    end
endmodule