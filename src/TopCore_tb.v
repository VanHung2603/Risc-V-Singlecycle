`timescale 1ns/1ps

module TopCore_tb;

    reg clk;
    reg rst;

    // IMEM wires
    wire [31:0] instr_addr;
    wire [31:0] instr_rdata;

    // DMEM wires
    wire        mem_we;
    wire        mem_re;
    wire [31:0] mem_addr;
    wire [31:0] mem_wdata;
    wire [31:0] mem_rdata;

    // Debug
    wire [31:0] debug_pc;
    wire        debug_reg_write;
    wire [31:0] debug_alu_result;

    //===============================
    // DUT (TopCore)
    //===============================
    TopCore dut (
        .clk(clk),
        .rst(rst),

        // IMEM
        .instr_addr(instr_addr),
        .instr_rdata(instr_rdata),

        // DMEM
        .mem_we(mem_we),
        .mem_re(mem_re),
        .mem_addr(mem_addr),
        .mem_wdata(mem_wdata),
        .mem_rdata(mem_rdata),

        // Debug
        .debug_pc(debug_pc),
        .debug_reg_write(debug_reg_write),
        .debug_rd_addr(),
        .debug_rd_data(),
        .debug_alu_result(debug_alu_result)
    );

    //===============================
    // IMEM
    //===============================
    IMem imem (
        .addr(instr_addr),
        .instr(instr_rdata)
    );

    //===============================
    // DMEM
    //===============================
    DMem dmem (
        .clk(clk),
        .we(mem_we),
        .re(mem_re),
        .addr(mem_addr),
        .wdata(mem_wdata),
        .rdata(mem_rdata)
    );

    //===============================
    // CLOCK
    //===============================
    initial clk = 0;
    always #5 clk = ~clk;

    //===============================
    // WAVEFORM
    //===============================
    // initial begin
    //     $dumpfile("TopCore_tb.vcd");
    //     $dumpvars(0, TopCore_tb);
    // end
    initial begin
        @(negedge rst);   // đợi reset = 0
        @(posedge clk);   // đợi 1 tick clock
        $dumpfile("TopCore_tb.vcd");
        $dumpvars(0, dut);   // dump từ đây → không có X
    end



    //===============================
    // MONITOR (GIỚI HẠN 10 CYCLES)
    //===============================
    integer cycle = 0;

    always @(posedge clk) begin
        cycle = cycle + 1;

        if (!rst && cycle <= 10) begin
            $display("PC=%08h | INSTR=%08h | ALU=%08h | RegWrite=%0b",
                instr_addr,
                instr_rdata,
                debug_alu_result,
                debug_reg_write
            );

            // $display("REGS: x1=%08h x2=%08h x3=%08h ", //x4=%08h x5=%08h x6=%08h\n
            //     dut.datapath.reg_file.registers[1],
            //     dut.datapath.reg_file.registers[2],
            //     dut.datapath.reg_file.registers[3]
            //     // dut.datapath.reg_file.registers[4],
            //     // dut.datapath.reg_file.registers[5],
            //     // dut.datapath.reg_file.registers[6]
            // );
            #1;
            $display("REGS: x14=%08h x15=%08h x16=%08h",
                dut.datapath.reg_file.registers[14],
                dut.datapath.reg_file.registers[15],
                dut.datapath.reg_file.registers[16]
            );
        end
    end

    initial begin
        #20;  // đợi reset xong (vì bạn reset 5 chu kỳ -> 10ns)
        $display("instr_addr=%h instr_rdata=%h", instr_addr, instr_rdata);
    end
    //===============================
    // MAIN SIMULATION
    //===============================
    initial begin
        rst = 1;
        repeat(5) @(posedge clk);
        rst = 0;

        $display("=== CPU bắt đầu chạy chương trình ===");

        repeat(50) @(posedge clk);

        $display("=== Kết thúc mô phỏng ===");
        $finish;
    end
    
endmodule
