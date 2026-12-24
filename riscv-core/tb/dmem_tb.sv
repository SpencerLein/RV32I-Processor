module dmem_tb();

    logic clk;
    logic mem_write;
    logic [2:0] funct3;
    logic [31:0] addr;
    logic [31:0] write_data;
    logic [31:0] read_data;

    int errors = 0;

    localparam B = 3'b000, H = 3'b001, W = 3'b010, BU = 3'b100, HU = 3'b101;

    dmem dut(.clk(clk), .mem_write(mem_write), .funct3(funct3), .addr(addr), .write_data(write_data), .read_data(read_data));

    initial clk = 0;
    always #5 clk = ~clk;

    //tasks

    task store(input logic [2:0] size, input logic [31:0] a, data, input logic en);
        @(negedge clk);
        funct3 = size; addr = a; write_data = data; mem_write = en;
        @(negedge clk);
        mem_write = 0;
    endtask

    task load(input logic [2:0] size, input logic [31:0] a, expected);
        funct3 = size; addr = a; #1;
        if (read_data !== expected) begin
            $display("FAIL funct3=%b addr=%0d: got=%h expected=%h", size, a, read_data, expected);
            errors++;
        end
    endtask

    initial begin

        $dumpfile("dmem.vcd");
        $dumpvars(0, dmem_tb);
        
        // words
        store(W, 8,  32'hDEADBEEF, 1);
        store(W, 12, 32'h12345678, 1);
        load (W, 8,  32'hDEADBEEF);
        load (W, 12, 32'h12345678);

        // write disabled: different data must NOT be stored
        store(W, 8, 32'h00000000, 0);
        load (W, 8, 32'hDEADBEEF);

        // sb changes one byte and leaves the other three alone
        store(W, 4, 32'h11223344, 1);
        store(B, 5, 32'hFFFFFFAA, 1);
        load (W, 4, 32'h1122AA44);
        store(B, 4, 32'h000000BB, 1);
        store(B, 6, 32'h000000CC, 1);
        store(B, 7, 32'h000000DD, 1);
        load (W, 4, 32'hDDCCAABB);

        // sh changes one half and leaves the other alone
        store(W, 16, 32'h11223344, 1);
        store(H, 18, 32'hFFFF8001, 1);
        load (W, 16, 32'h80013344);
        store(H, 16, 32'h00007FFE, 1);
        load (W, 16, 32'h80017FFE);

        // byte loads: DEADBEEF is EF, BE, AD, DE from the lowest address up
        load(B,  8,  32'hFFFFFFEF);
        load(BU, 8,  32'h000000EF);
        load(BU, 9,  32'h000000BE);
        load(BU, 10, 32'h000000AD);
        load(B,  11, 32'hFFFFFFDE);
        load(B,  12, 32'h00000078);   // positive byte: no sign bits

        // halfword loads
        load(H,  8,  32'hFFFFBEEF);
        load(HU, 8,  32'h0000BEEF);
        load(H,  10, 32'hFFFFDEAD);
        load(HU, 10, 32'h0000DEAD);
        load(H,  12, 32'h00005678);   // positive half

        $display("done, %0d errors", errors);
        $finish;

    end
endmodule