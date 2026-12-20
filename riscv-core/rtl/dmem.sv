module dmem(
    input logic clk, 
    input logic mem_write,
    input logic [31:0] addr,
    input logic [31:0] write_data,
    output logic [31:0] read_data
);
//64 words 32 width
logic [31:0] mem [0:63];

//write on clock edge when mem_write is 1
always_ff @(posedge clk) begin
    if(mem_write == 1) begin
        mem[addr[7:2]] <= write_data;
    end
end

//read_data = the word at addr
assign read_data = mem[addr[7:2]];

endmodule