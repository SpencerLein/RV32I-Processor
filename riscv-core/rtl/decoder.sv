//reads instruction and sets control signals
module decoder(
    input logic [31:0] inst,
    output logic reg_write, mem_write, alu_src, mem_to_reg,
    output logic [3:0] alu_op
);

logic [6:0] opcode;
logic [2:0] funct_3;
logic       funct7_5;

assign opcode = inst[6:0];
assign funct_3 = inst[14:12];
assign funct7_5 = inst[30];

always_comb begin

    reg_write = 1'd0;
    mem_write = 1'b0;
    alu_src = 1'b0;
    mem_to_reg = 1'b0;
    alu_op = 4'd0;

    case(opcode)

        7'b0110011: begin   //R-Type
            reg_write = 1'b1;
            case(funct_3)
                3'b000: alu_op = funct7_5 ? 4'd1 : 4'd0;
                3'b111: alu_op = 4'd2;
                3'b110: alu_op = 4'd3;
                default: alu_op = 4'd0;
            endcase
        end
        7'b0010011: begin                       // I-type ALU
            reg_write = 1'b1;
            alu_src   = 1'b1;
            case (funct_3)
            3'b000:  alu_op = 4'd0;                     // addi
            3'b111:  alu_op = 4'd2;                     // andi
            3'b110:  alu_op = 4'd3;                     // ori
            default: alu_op = 4'd0;
            endcase
        end
        7'b0000011: begin                       // load
            reg_write  = 1'b1;
            alu_src    = 1'b1;
            mem_to_reg = 1'b1;
        end
        7'b0100011: begin                       // store
            mem_write = 1'b1;
            alu_src   = 1'b1;
        end
        default: ;
    endcase
end
endmodule