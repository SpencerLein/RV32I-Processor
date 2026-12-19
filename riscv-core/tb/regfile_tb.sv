
module regfile_tb;

    logic clk;
    logic reg_write;
    logic [4:0] rs1, rs2, rd;
    logic [31:0] write_data;
    logic [31:0] rs1_data, rs2_data;

    int errors = 0;

    regfile dut (.clk(clk), .reg_write(reg_write), .rs1(rs1), .rs2(rs2), .rd(rd), .write_data(write_data), .rs1_data(rs1_data), .rs2_data(rs2_data));

    initial clk = 0;
    always #5 clk = ~clk;

    task write_reg(input logic [4:0] r, input logic [31:0] data);
        @(negedge clk);
        rd = r;
        write_data = data;
        reg_write = 1;
        @(negedge clk);
        reg_write = 0;
    endtask

    task check1(input logic [4:0] r, input logic [31:0] expected);
        rs1 = r;
        #1;
        if(rs1_data !== expected) begin
            $display("FAIL x%0d: got=%h expected=%h", r, rs1_data, expected);
            errors++;
        end
    endtask

    task check2(input logic [4:0] r, input logic [31:0] expected);
        rs2 = r;
        #1;
        if(rs2_data !== expected) begin
            $display("FAIL x%0d: got=%h expected=%h", r, rs2_data, expected);
            errors++;
        end
    endtask

    //read back and check  
    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);

        //start with known 
        reg_write = 0; rs1 = 0; rs2 = 0; rd = 0; write_data = 32'd0;

        //Tests

        //known values
        write_reg(5'd1, 32'hA5);
        check1(5'd1, 32'hA5);
        
        //x0
        write_reg(5'd0, 32'd0);
        check1(5'd0, 32'd0);

        //no write
        write_reg(5'd4, 32'd15);
        @(negedge clk);
        rd = 5'd4;
        write_data = 32'd17;
        reg_write = 0;
        @(negedge clk);
        check1(5'd4, 32'd15);
        //two reads
        write_reg(5'd2, 32'd0);
        write_reg(5'd3, 32'd0);
        rs1 = 2;
        rs2 = 3; #1;
        check1(5'd2, 32'd0);
        check2(5'd3, 32'd0);
        $display("done, %0d errors", errors);
        $finish;
    end
endmodule