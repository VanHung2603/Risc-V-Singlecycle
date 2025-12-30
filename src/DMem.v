// DMem.v - Data Memory (byte-addressed, dùng cùng program.hex với IMem)

module DMem #(
    parameter DEPTH_BYTES = 4096
)(
    input  wire        clk,
    input  wire        we,       // write enable
    input  wire        re,       // read enable
    input  wire [31:0] addr,     // byte address
    input  wire [31:0] wdata,    // data to write
    output wire [31:0] rdata     // data read
);

    // RAM theo byte
    reg [7:0] mem [0:DEPTH_BYTES-1];

    initial begin
        $display("Loading program.hex (BYTE MODE) into DMEM");
        $readmemh("program.hex", mem);
    end

    // Đọc 32-bit little-endian
    wire [31:0] read_word = {
        mem[addr + 3],
        mem[addr + 2],
        mem[addr + 1],
        mem[addr + 0]
    };

    assign rdata = re ? read_word : 32'b0;

    // Ghi 32-bit little-endian
    always @(posedge clk) begin
        if (we) begin
            mem[addr + 0] <= wdata[7:0];
            mem[addr + 1] <= wdata[15:8];
            mem[addr + 2] <= wdata[23:16];
            mem[addr + 3] <= wdata[31:24];
        end
    end

endmodule
