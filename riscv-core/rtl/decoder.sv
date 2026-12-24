module decoder (
  input  logic [31:0] inst,
  output logic        reg_write, mem_write, alu_src, mem_to_reg,
  output logic        branch, jal, jalr, link, lui, auipc, halt,
  output logic [3:0]  alu_op
);
  logic [6:0] opcode;
  logic [2:0] funct3;
  logic       funct7_5;

  assign opcode   = inst[6:0];
  assign funct3   = inst[14:12];
  assign funct7_5 = inst[30];

  always_comb begin
    reg_write = 1'b0; mem_write = 1'b0;
    alu_src = 1'b0; mem_to_reg = 1'b0; alu_op = 4'd0;
    branch = 1'b0; jal = 1'b0; jalr = 1'b0; link = 1'b0;
    lui = 1'b0; auipc = 1'b0; halt = 1'b0;

    case (opcode)
      7'b0110011: begin                       // R-type
        reg_write = 1'b1;
        case (funct3)
          3'b000:  alu_op = funct7_5 ? 4'd1 : 4'd0;   // sub or add
          3'b001:  alu_op = 4'd5;                     // sll
          3'b010:  alu_op = 4'd8;                     // slt
          3'b011:  alu_op = 4'd9;                     // sltu
          3'b100:  alu_op = 4'd4;                     // xor
          3'b101:  alu_op = funct7_5 ? 4'd7 : 4'd6;   // sra or srl
          3'b110:  alu_op = 4'd3;                     // or
          3'b111:  alu_op = 4'd2;                     // and
          default: alu_op = 4'd0;
        endcase
      end
      7'b0010011: begin                       // I-type ALU
        reg_write = 1'b1;
        alu_src   = 1'b1;
        case (funct3)
          3'b000:  alu_op = 4'd0;                     // addi (never check inst[30] here)
          3'b001:  alu_op = 4'd5;                     // slli
          3'b010:  alu_op = 4'd8;                     // slti
          3'b011:  alu_op = 4'd9;                     // sltiu
          3'b100:  alu_op = 4'd4;                     // xori
          3'b101:  alu_op = funct7_5 ? 4'd7 : 4'd6;   // srai or srli
          3'b110:  alu_op = 4'd3;                     // ori
          3'b111:  alu_op = 4'd2;                     // andi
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
      7'b1100011: begin                       // branch
        branch = 1'b1;
      end
      7'b1101111: begin                       // jal
        reg_write = 1'b1;
        jal       = 1'b1;
        link      = 1'b1;
      end
      7'b1100111: begin                       // jalr
        reg_write = 1'b1;
        alu_src   = 1'b1;
        jalr      = 1'b1;
        link      = 1'b1;
      end
      7'b0110111: begin                       // lui
        reg_write = 1'b1;
        lui       = 1'b1;
      end
      7'b0010111: begin                       // auipc
        reg_write = 1'b1;
        auipc     = 1'b1;
      end
      7'b0001111: ;                           // fence: NOP
      7'b1110011: begin                       // ecall, ebreak: stop the core
        halt = 1'b1;
      end
      default: ;
    endcase
  end
endmodule