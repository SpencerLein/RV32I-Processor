module regfile(
    input logic clk,
    input logic reg_write,
    input logic [4:0] rs1 ,rs2, rd,
    input logic [31:0] write_data,
    output logic [31:0] rs1_data, rs2_data
);

//STORAGE
logic [31:0] regs [0:31];

//WRITE
always_ff @(posedge clk) begin 

    if(reg_write == 1'd1 && rd != 0) begin 
        regs[rd] <= write_data;
    end
    
end

//READ
assign rs1_data =  (rs1 == 5'd0) ? 32'd0 : regs[rs1];
assign rs2_data =  (rs2 == 5'd0) ? 32'd0 : regs[rs2];


endmodule