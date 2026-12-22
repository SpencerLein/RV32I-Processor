module branch_u(
    input logic [31:0] a, b,
    input logic [2:0] funct3,
    input logic branch,
    output logic taken
);

    logic cond;
    always_comb begin
        case(funct3)
            3'b000: cond = (a==b);
            3'b001: cond = (a != b); //BNE
            3'b100: cond = ($signed(a) < $signed(b)); //BLT SIGNED
            3'b101: cond = ($signed(a) >= $signed(b)); //BGE SIGNED
            3'b110: cond = (a < b); //BLTU UNSIGNED
            3'b111: cond = (a >= b); //BGEU UNSIGNED
            default: cond = 1'b0;
        endcase
    end
    assign taken = branch & cond;
endmodule