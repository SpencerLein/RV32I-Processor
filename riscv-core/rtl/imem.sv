module imem(
    //pc address
    input logic [31:0] addr,
    //32-bit instruction at addr
    output logic [31:0] inst
);
    //storage, 64 slots, each 32 bits wide, so it holds up to 64 instructions
    logic [31:0] mem [0:63];

    //reads text file of hex numbers and puts into mem
    initial $readmemh("sw/program.hex", mem);

    //pc counts in bytes, so need to divide byte address by 4 to get the word number
    //dividing by 4 drops bottom 2 bits
    assign inst = mem[addr[7:2]];

endmodule