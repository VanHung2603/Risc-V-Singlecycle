module CPU_System (
    input wire clk,
    input wire rst
);

    wire [31:0] instr_addr, instr_rdata;
    wire [31:0] mem_addr, mem_wdata, mem_rdata;
    wire        mem_we;

    TopCore core (
        .clk(clk),
        .rst(rst),
        .instr_addr(instr_addr),
        .instr_rdata(instr_rdata),
        .mem_we(mem_we),
        .mem_addr(mem_addr),
        .mem_wdata(mem_wdata),
        .mem_rdata(mem_rdata)
    );

    IMem imem (
        .addr(instr_addr),
        .rdata(instr_rdata)
    );

    DMem dmem (
        .clk(clk),
        .we(mem_we),
        .addr(mem_addr),
        .wdata(mem_wdata),
        .rdata(mem_rdata)
    );

endmodule
