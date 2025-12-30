`timescale 1ns/1ps

// Testbench cho module RegFile
module RegFile_tb;

    // Khai báo tín hiệu
    reg         clk;
    reg         rst;
    reg         RegWrite;
    reg  [4:0]  rs1_addr;
    reg  [4:0]  rs2_addr;
    reg  [4:0]  rd_addr;
    reg  [31:0] rd_data;
    wire [31:0] rs1_data;
    wire [31:0] rs2_data;

    // Khởi tạo module RegFile
    RegFile uut (
        .clk(clk),
        .rst(rst),
        .RegWrite(RegWrite),
        .rs1_addr(rs1_addr),
        .rs2_addr(rs2_addr),
        .rd_addr(rd_addr),
        .rd_data(rd_data),
        .rs1_data(rs1_data),
        .rs2_data(rs2_data)
    );

    // Tạo clock 10ns period (100MHz)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Biến đếm test cases
    integer passed = 0;
    integer failed = 0;
    integer i;

    // Task kiểm tra đọc thanh ghi
    task check_read;
        input [4:0]  addr1;
        input [4:0]  addr2;
        input [31:0] expected1;
        input [31:0] expected2;
        input [8*40:1] test_name;
        begin
            rs1_addr = addr1;
            rs2_addr = addr2;
            #1; // Chờ tín hiệu ổn định (combinational read)
            
            if (rs1_data === expected1 && rs2_data === expected2) begin
                $display("[PASS] %s", test_name);
                $display("       rs1[%0d]=%h, rs2[%0d]=%h", addr1, rs1_data, addr2, rs2_data);
                passed = passed + 1;
            end else begin
                $display("[FAIL] %s", test_name);
                $display("       rs1[%0d]: Expected=%h, Got=%h", addr1, expected1, rs1_data);
                $display("       rs2[%0d]: Expected=%h, Got=%h", addr2, expected2, rs2_data);
                failed = failed + 1;
            end
        end
    endtask

    // Task ghi vào thanh ghi
    task write_reg;
        input [4:0]  addr;
        input [31:0] data;
        input [8*30:1] test_name;
        begin
            @(posedge clk);
            #1;
            rd_addr = addr;
            rd_data = data;
            RegWrite = 1;
            $display("       Writing x%0d = %h (%s)", addr, data, test_name);
            @(posedge clk);
            #1;
            RegWrite = 0;
        end
    endtask

    // Testbench chính
    initial begin
        $display("=== Bat dau Test Register File ===\n");
        
        // Khởi tạo tín hiệu
        rst = 0;
        RegWrite = 0;
        rs1_addr = 0;
        rs2_addr = 0;
        rd_addr = 0;
        rd_data = 0;

        // Test 1: Reset tất cả thanh ghi
        $display("--- Test 1: Reset ---");
        rst = 1;
        @(posedge clk);
        @(posedge clk);
        rst = 0;
        check_read(5'd5, 5'd10, 32'h0, 32'h0, "All registers should be 0 after reset");

        // Test 2: Ghi và đọc thanh ghi bình thường
        $display("\n--- Test 2: Write and Read Normal Registers ---");
        write_reg(5'd1, 32'hDEADBEEF, "x1 = 0xDEADBEEF");
        write_reg(5'd2, 32'h12345678, "x2 = 0x12345678");
        write_reg(5'd31, 32'hFFFFFFFF, "x31 = 0xFFFFFFFF");
        
        check_read(5'd1, 5'd2, 32'hDEADBEEF, 32'h12345678, "Read x1 and x2");
        check_read(5'd31, 5'd1, 32'hFFFFFFFF, 32'hDEADBEEF, "Read x31 and x1");

        // Test 3: Kiểm tra x0 luôn = 0 (đọc)
        $display("\n--- Test 3: x0 Always Returns 0 (Read) ---");
        check_read(5'd0, 5'd1, 32'h0, 32'hDEADBEEF, "x0 should be 0, x1 normal");
        check_read(5'd0, 5'd0, 32'h0, 32'h0, "Both x0 should be 0");

        // Test 4: Kiểm tra x0 không thể ghi được (write protection)
        $display("\n--- Test 4: x0 Write Protection ---");
        write_reg(5'd0, 32'hBADBAD00, "Attempt to write x0");
        check_read(5'd0, 5'd1, 32'h0, 32'hDEADBEEF, "x0 still 0 after write attempt");

        // Test 5: Ghi đè thanh ghi
        $display("\n--- Test 5: Overwrite Registers ---");
        write_reg(5'd1, 32'hAAAAAAAA, "Overwrite x1");
        write_reg(5'd2, 32'h55555555, "Overwrite x2");
        check_read(5'd1, 5'd2, 32'hAAAAAAAA, 32'h55555555, "x1 and x2 updated");

        // Test 6: Đọc và ghi đồng thời
        $display("\n--- Test 6: Simultaneous Read and Write ---");
        write_reg(5'd5, 32'h11111111, "Write x5");
        @(posedge clk);
        #1;
        // Ghi x5, đồng thời đọc x5 (đọc giá trị cũ)
        rd_addr = 5'd5;
        rd_data = 32'h22222222;
        RegWrite = 1;
        rs1_addr = 5'd5;
        #1;
        if (rs1_data === 32'h11111111) begin
            $display("[PASS] Read old value during write");
            $display("       rs1[5]=%h (old value)", rs1_data);
            passed = passed + 1;
        end else begin
            $display("[FAIL] Read should get old value during write");
            $display("       Expected=%h, Got=%h", 32'h11111111, rs1_data);
            failed = failed + 1;
        end
        @(posedge clk);
        #1;
        RegWrite = 0;
        
        // Sau clock, đọc lại sẽ thấy giá trị mới
        check_read(5'd5, 5'd5, 32'h22222222, 32'h22222222, "Read new value after write");

        // Test 7: Ghi nhiều thanh ghi liên tiếp
        $display("\n--- Test 7: Sequential Writes ---");
        write_reg(5'd10, 32'h00000001, "x10 = 1");
        write_reg(5'd11, 32'h00000002, "x11 = 2");
        write_reg(5'd12, 32'h00000004, "x12 = 4");
        write_reg(5'd13, 32'h00000008, "x13 = 8");
        
        check_read(5'd10, 5'd11, 32'h00000001, 32'h00000002, "x10=1, x11=2");
        check_read(5'd12, 5'd13, 32'h00000004, 32'h00000008, "x12=4, x13=8");

        // Test 8: RegWrite = 0 (không ghi)
        $display("\n--- Test 8: RegWrite Disabled ---");
        @(posedge clk);
        #1;
        rd_addr = 5'd10;
        rd_data = 32'hFFFFFFFF;
        RegWrite = 0; // Tắt ghi
        @(posedge clk);
        #1;
        check_read(5'd10, 5'd10, 32'h00000001, 32'h00000001, "x10 unchanged (RegWrite=0)");

        // Test 9: Reset giữa chừng
        $display("\n--- Test 9: Mid-operation Reset ---");
        rst = 1;
        @(posedge clk);
        @(posedge clk);
        rst = 0;
        check_read(5'd1, 5'd2, 32'h0, 32'h0, "All registers cleared after reset");
        check_read(5'd10, 5'd31, 32'h0, 32'h0, "More registers cleared");

        // Test 10: Kiểm tra tất cả 32 thanh ghi
        $display("\n--- Test 10: Test All 32 Registers ---");
        for (i = 1; i < 32; i = i + 1) begin
            @(posedge clk);
            #1;
            rd_addr = i;
            rd_data = i * 32'h01010101;
            RegWrite = 1;
            @(posedge clk);
            #1;
            RegWrite = 0;
        end
        
        // Đọc ngẫu nhiên một vài thanh ghi
        check_read(5'd1, 5'd5, 32'h01010101, 32'h05050505, "x1=0x01010101, x5=0x05050505");
        check_read(5'd15, 5'd31, 32'h0F0F0F0F, 32'h1F1F1F1F, "x15, x31");

        // Tổng kết kết quả
        $display("\n=== Ket qua Test ===");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("Total:  %0d", passed + failed);
        
        if (failed == 0) begin
            $display("\n[SUCCESS] Tat ca test cases deu PASS!");
        end else begin
            $display("\n[ERROR] Co %0d test cases FAILED!", failed);
        end
        
        #50;
        $finish;
    end

    // Dump waveform cho GTKWave
    initial begin
        $dumpfile("regfile_waveform.vcd");
        $dumpvars(0, RegFile_tb);
    end

endmodule