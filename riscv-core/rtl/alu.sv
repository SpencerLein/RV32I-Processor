module alu ( 
    input logic [31:0] a, b,
    //operation (tells ALU which calculation to preform)
    input logic [3:0] op,
    //output
    output logic [31:0] y 
    );

    //shift amount
    logic [4:0] shift_am;
    assign shift_am = b[4:0];
    always_comb begin
        case (op)
            4'd0: y = a + b; // ADD
            4'd1: y = a - b; // SUB
            4'd2: y = a & b; // AND
            4'd3: y = a | b; // OR
            4'd4: y = a ^ b; // XOR
            4'd5: y = a << shift_am; // SLL (shift left)
            4'd6: y = a >> shift_am; // SRL (shift right)
            4'd7: y = $signed(a) >>> shift_am; // SRA (shift right keep sign)
            4'd8: y = {31'd0, $signed(a) < $signed(b)}; // SLT (signed less-than)
            4'd9: y = {31'd0, a < b}; // SLTU (unsigned less-than)
        default: y = 32'd0;
        endcase
    end
endmodule