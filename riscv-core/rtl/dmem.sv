module dmem(
    input logic clk, 
    input logic mem_write,
    input logic [2:0] funct3, 
    input logic [31:0] addr,
    input logic [31:0] write_data,
    output logic [31:0] read_data
);
    //64 words 32 width
    logic [31:0] mem [0:4095];

    logic [11:0]  word;       // which word
    logic [4:0]  shift;      // bit position of the byte inside the word: 0, 8, 16, 24
    assign word  = addr[13:2];
    assign shift = {addr[1:0], 3'b000};

    // STORE: pick which bytes to write, and slide the data into position
    logic [3:0]  byte_en;
    logic [31:0] store_data;
    assign store_data = write_data << shift;

    always_comb begin
        case (funct3)
            3'b000:  byte_en = 4'b0001 << addr[1:0];   // sb
            3'b001:  byte_en = 4'b0011 << addr[1:0];   // sh
            3'b010:  byte_en = 4'b1111;                // sw
            default: byte_en = 4'b0000;
        endcase
    end

    always_ff @(posedge clk) begin
        if (mem_write) begin
            if (byte_en[0]) mem[word][7:0]   <= store_data[7:0];
            if (byte_en[1]) mem[word][15:8]  <= store_data[15:8];
            if (byte_en[2]) mem[word][23:16] <= store_data[23:16];
            if (byte_en[3]) mem[word][31:24] <= store_data[31:24];
        end
    end

    // LOAD: slide the wanted byte down to bit 0, then extend it
    logic [31:0] load_data;
    assign load_data = mem[word] >> shift;

    always_comb begin
        case (funct3)
            3'b000:  read_data = {{24{load_data[7]}}, load_data[7:0]};  // lb: sign-extend
            3'b001:  read_data = {{16{load_data[15]}}, load_data[15:0]}; // lh:  sign-extend halfword
            3'b101:  read_data = {16'd0, load_data[15:0]};                // lhu: zero-extend halfword
            3'b100:  read_data = {24'd0, load_data[7:0]};               // lbu: zero-extend
            default: read_data = load_data;                             // lw
        endcase
    end
endmodule