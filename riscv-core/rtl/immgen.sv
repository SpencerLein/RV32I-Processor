module immgen (
  input  logic [31:0] inst,
  output logic [31:0] imm
);
  always_comb begin
    case (inst[6:0])
      7'b0010011,
      7'b0000011,
      7'b1100111: imm = {{20{inst[31]}}, inst[31:20]};                                      // I: 20 + 12
      7'b0100011: imm = {{20{inst[31]}}, inst[31:25], inst[11:7]};                          // S: 20 + 7 + 5
      7'b1100011: imm = {{19{inst[31]}}, inst[31], inst[7], inst[30:25], inst[11:8], 1'b0}; // B: 19 + 13
      7'b0110111,
      7'b0010111: imm = {inst[31:12], 12'b0};                                               // U: 20 + 12
      7'b1101111: imm = {{11{inst[31]}}, inst[31], inst[19:12], inst[20], inst[30:21], 1'b0}; // J: 11 + 21
      default:    imm = 32'd0;
    endcase
  end
endmodule