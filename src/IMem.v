// module IMem #(
//     parameter DEPTH_BYTES = 4096
// )(
//     input  wire [31:0] addr,
//     output wire [31:0] instr
// );

//     reg [7:0] mem [0:DEPTH_BYTES-1];

//     initial begin
//         $display("Loading program.hex (BYTE MODE)");
//         $readmemh("program.hex", mem);
//     end

//     assign instr = {
//         mem[addr + 3],
//         mem[addr + 2],
//         mem[addr + 1],
//         mem[addr + 0]
//     };

// endmodule
module IMem #(
    parameter DEPTH_BYTES = 4096
)(
    input  wire [31:0] addr,        // PC (byte address)
    output wire [31:0] instr
);

    reg [7:0] mem [0:DEPTH_BYTES-1];

    initial begin
        $display("Loading program.hex (BYTE MODE)");
        $readmemh("program.hex", mem);
        end

    wire [31:0] byte_addr = addr;   // CPU dùng PC theo byte

    assign instr = {
        mem[byte_addr + 3],
        mem[byte_addr + 2],
        mem[byte_addr + 1],
        mem[byte_addr + 0]
    };

endmodule
