module dmem_tb();

    logic clk;
    logic mem_write;
    logic [31:0] addr;
    logic [31:0] write_data;
    logic [31:0] read_data;

    int errors = 0;

    dmem dut(.clk(clk), .mem_write(mem_write), .addr(addr), .write_data(write_data), .read_data(read_data));

    initial clk = 0;
    always #5 clk = ~clk;

    //tasks

    //start on falling edge then assign addr, data, mem, fall, mem =0
    task write_mem(input logic [31:0] a, input logic [31:0] data);
        @(negedge clk);
        addr = a;
        write_data = data;
        mem_write = 1;
        @(negedge clk);
        mem_write = 0;
    endtask

    task read(input logic [31:0] a, input logic [31:0] expected);
        addr = a;
        #1;
        if(read_data !== expected) begin
            $display("FAIL addr=%0d: got=%h expected=%h", a, read_data, expected);
            errors++;
        end
    endtask

    initial begin

        $dumpfile("dmem.vcd");
        $dumpvars(0, dmem_tb);
        //write value to address 8 and read back
        write_mem(32'd8, 32'hDEADBEEF);
        read(32'd8, 32'hDEADBEEF);
        //write second address and confirm first is unchanged
        write_mem(32'd12, 32'h12345678);
        read(32'd12, 32'h12345678);
        read(32'd8, 32'hDEADBEEF);
        //try a write with mem_write = 0 and confirm nothing changes
        mem_write = 0;
        write_mem(32'd8, 32'hDEADBEEF);
        read(32'd8, 32'hDEADBEEF);
        mem_write = 1;
        //write at address 4, then read at 5, 6, 7. All should return same word
        write_mem(32'd4, 32'hC0FFEE67);
        read(32'd4, 32'hC0FFEE67);
        read(32'd5, 32'hC0FFEE67);
        read(32'd6, 32'hC0FFEE67);
        read(32'd7, 32'hC0FFEE67);

        $display("done, %0d errors", errors);
        $finish;

    end
endmodule