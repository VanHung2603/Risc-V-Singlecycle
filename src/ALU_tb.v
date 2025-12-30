
`timescale 1ns/1ps

// Testbench cho module ALU
module ALU_tb;

    // Khai báo tín hiệu
    reg  [31:0] A;
    reg  [31:0] B;
    reg  [3:0]  ALUControl;
    wire [31:0] Result;
    wire        Zero;

    // Khởi tạo module ALU
    ALU uut (
        .A(A),
        .B(B),
        .ALUControl(ALUControl),
        .Result(Result),
        .Zero(Zero)
    );

    // Định nghĩa các mã điều khiển (giống trong ALU.v)
    localparam ALU_ADD  = 4'b0000;
    localparam ALU_SUB  = 4'b0001;
    localparam ALU_AND  = 4'b0010;
    localparam ALU_OR   = 4'b0011;
    localparam ALU_XOR  = 4'b0100;
    localparam ALU_SLT  = 4'b0101;
    localparam ALU_SLTU = 4'b0110;
    localparam ALU_SLL  = 4'b0111;
    localparam ALU_SRL  = 4'b1000;
    localparam ALU_SRA  = 4'b1001;

    // Biến đếm test cases
    integer passed = 0;
    integer failed = 0;

    // Task kiểm tra kết quả
    task check_result;
        input [31:0] expected;
        input [0:0]  expected_zero;
        input [8*20:1] test_name;
        begin
            #1; // Chờ tín hiệu ổn định
            if (Result === expected && Zero === expected_zero) begin
                $display("[PASS] %s: A=%h, B=%h, Result=%h, Zero=%b", 
                         test_name, A, B, Result, Zero);
                passed = passed + 1;
            end else begin
                $display("[FAIL] %s: A=%h, B=%h, Expected=%h/%b, Got=%h/%b", 
                         test_name, A, B, expected, expected_zero, Result, Zero);
                failed = failed + 1;
            end
        end
    endtask

    // Testbench chính
    initial begin
        $display("=== Bắt đầu Test ALU Module ===\n");
        
        // Test 1: ADD - Phép cộng
        $display("--- Test ADD ---");
        A = 32'h0000_0010; B = 32'h0000_0020; ALUControl = ALU_ADD;
        check_result(32'h0000_0030, 1'b0, "ADD: 16 + 32");
        
        A = 32'hFFFF_FFFF; B = 32'h0000_0001; ALUControl = ALU_ADD;
        check_result(32'h0000_0000, 1'b1, "ADD: -1 + 1 = 0");

        // Test 2: SUB - Phép trừ
        $display("\n--- Test SUB ---");
        A = 32'h0000_0050; B = 32'h0000_0030; ALUControl = ALU_SUB;
        check_result(32'h0000_0020, 1'b0, "SUB: 80 - 48");
        
        A = 32'h0000_0020; B = 32'h0000_0020; ALUControl = ALU_SUB;
        check_result(32'h0000_0000, 1'b1, "SUB: 32 - 32 = 0");

        // Test 3: AND - Phép AND logic
        $display("\n--- Test AND ---");
        A = 32'hFF00_FF00; B = 32'h0F0F_0F0F; ALUControl = ALU_AND;
        check_result(32'h0F00_0F00, 1'b0, "AND: bitmask");

        // Test 4: OR - Phép OR logic
        $display("\n--- Test OR ---");
        A = 32'h1234_5678; B = 32'h8765_4321; ALUControl = ALU_OR;
        check_result(32'h9775_5779, 1'b0, "OR: combine bits");

        // Test 5: XOR - Phép XOR logic
        $display("\n--- Test XOR ---");
        A = 32'hFFFF_FFFF; B = 32'hFFFF_FFFF; ALUControl = ALU_XOR;
        check_result(32'h0000_0000, 1'b1, "XOR: same values");
        
        A = 32'hAAAA_AAAA; B = 32'h5555_5555; ALUControl = ALU_XOR;
        check_result(32'hFFFF_FFFF, 1'b0, "XOR: toggle bits");

        // Test 6: SLT - Set Less Than (signed)
        $display("\n--- Test SLT (signed) ---");
        A = 32'h0000_0005; B = 32'h0000_000A; ALUControl = ALU_SLT;
        check_result(32'h0000_0001, 1'b0, "SLT: 5 < 10");
        
        A = 32'hFFFF_FFFF; B = 32'h0000_0001; ALUControl = ALU_SLT;
        check_result(32'h0000_0001, 1'b0, "SLT: -1 < 1");
        
        A = 32'h0000_000A; B = 32'h0000_0005; ALUControl = ALU_SLT;
        check_result(32'h0000_0000, 1'b1, "SLT: 10 !< 5");

        // Test 7: SLTU - Set Less Than Unsigned
        $display("\n--- Test SLTU (unsigned) ---");
        A = 32'h0000_0005; B = 32'h0000_000A; ALUControl = ALU_SLTU;
        check_result(32'h0000_0001, 1'b0, "SLTU: 5 < 10");
        
        A = 32'hFFFF_FFFF; B = 32'h0000_0001; ALUControl = ALU_SLTU;
        check_result(32'h0000_0000, 1'b1, "SLTU: 0xFFFFFFFF !< 1");

        // Test 8: SLL - Shift Left Logical
        $display("\n--- Test SLL ---");
        A = 32'h0000_0001; B = 32'h0000_0004; ALUControl = ALU_SLL;
        check_result(32'h0000_0010, 1'b0, "SLL: 1 << 4");
        
        A = 32'h8000_0000; B = 32'h0000_0001; ALUControl = ALU_SLL;
        check_result(32'h0000_0000, 1'b1, "SLL: overflow");

        // Test 9: SRL - Shift Right Logical
        $display("\n--- Test SRL ---");
        A = 32'h0000_0010; B = 32'h0000_0002; ALUControl = ALU_SRL;
        check_result(32'h0000_0004, 1'b0, "SRL: 16 >> 2");
        
        A = 32'h8000_0000; B = 32'h0000_0001; ALUControl = ALU_SRL;
        check_result(32'h4000_0000, 1'b0, "SRL: unsigned shift");

        // Test 10: SRA - Shift Right Arithmetic
        $display("\n--- Test SRA ---");
        A = 32'h0000_0010; B = 32'h0000_0002; ALUControl = ALU_SRA;
        check_result(32'h0000_0004, 1'b0, "SRA: positive");
        
        A = 32'h8000_0000; B = 32'h0000_0001; ALUControl = ALU_SRA;
        check_result(32'hC000_0000, 1'b0, "SRA: sign extend");
        
        A = 32'hFFFF_FFF0; B = 32'h0000_0002; ALUControl = ALU_SRA;
        check_result(32'hFFFF_FFFC, 1'b0, "SRA: negative");

        // Test 11: Edge cases
        $display("\n--- Test Edge Cases ---");
        A = 32'h0000_0000; B = 32'h0000_0000; ALUControl = ALU_ADD;
        check_result(32'h0000_0000, 1'b1, "ADD: 0 + 0");
        
        A = 32'hFFFF_FFFF; B = 32'hFFFF_FFFF; ALUControl = ALU_ADD;
        check_result(32'hFFFF_FFFE, 1'b0, "ADD: overflow");

        // Tổng kết kết quả
        $display("\n=== Ket qua Test ===");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("Total:  %0d", passed + failed);
        
        if (failed == 0) begin
            $display("\n[SUCCESS] Tat ca test cases đeu PASS!");
        end else begin
            $display("\n[ERROR] Co %0d test cases FAILED!", failed);
        end
        
        $finish;
    end

    // Dump waveform cho GTKWave (tùy chọn)
    initial begin
        $dumpfile("alu_waveform.vcd");
        $dumpvars(0, ALU_tb);
    end

endmodule