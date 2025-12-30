`timescale 1ns/1ps

// Testbench cho module Datapath
module Datapath_tb;

    // Khai báo tín hiệu
    reg         clk;
    reg         rst;
    reg  [31:0] Instruction;
    reg  [31:0] ReadData;
    reg         RegWrite;
    reg         ALUSrc;
    reg         MemToReg;
    reg  [1:0]  PCSrc;
    reg  [3:0]  ALUControl;
    
    
    reg         JALRSrc;
wire [6:0]  Opcode;
    wire [2:0]  Funct3;
    wire        Funct7;
    wire        Zero;
    wire [31:0] PC;
    wire [31:0] ALUResult;
    wire [31:0] WriteData;

    // Biến đếm test cases
    integer passed = 0;
    integer failed = 0;

    // Dùng trong Test 8
    reg [31:0] old_pc;

    // Khởi tạo module Datapath
    Datapath uut (
        .clk(clk),
        .rst(rst),
        .Instruction(Instruction),
        .ReadData(ReadData),
        .RegWrite(RegWrite),
        .ALUSrc(ALUSrc),
        .MemToReg(MemToReg),
        .JALRSrc(JALRSrc),
        .PCSrc(PCSrc),
        .ALUControl(ALUControl),
        .Opcode(Opcode),
        .Funct3(Funct3),
        .Funct7(Funct7),
        .Zero(Zero),
        .PC(PC),
        .ALUResult(ALUResult),
        .WriteData(WriteData)
    );

    // Tạo clock 10ns period (100MHz)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // ===== Helpers =====

    // Function tạo lệnh R-type
    function [31:0] make_r_type;
        input [6:0] opcode;
        input [4:0] rd;
        input [2:0] funct3;
        input [4:0] rs1;
        input [4:0] rs2;
        input [6:0] funct7;
        begin
            make_r_type = {funct7, rs2, rs1, funct3, rd, opcode};
        end
    endfunction

    // Function tạo lệnh I-type
    function [31:0] make_i_type;
        input [6:0] opcode;
        input [4:0] rd;
        input [2:0] funct3;
        input [4:0] rs1;
        input [11:0] imm;
        begin
            make_i_type = {imm, rs1, funct3, rd, opcode};
        end
    endfunction

    // Function tạo lệnh B-type (BEQ/BNE/BLT/…)
    function [31:0] make_b_type;
        input [2:0] funct3;
        input [4:0] rs1;
        input [4:0] rs2;
        input [12:0] imm13;
        reg   [31:0] inst;
        begin
            inst          = 32'b0;
            inst[6:0]     = 7'b1100011;
            inst[14:12]   = funct3;
            inst[19:15]   = rs1;
            inst[24:20]   = rs2;
            inst[31]      = imm13[12];
            inst[30:25]   = imm13[10:5];
            inst[11:8]    = imm13[4:1];
            inst[7]       = imm13[11];
            make_b_type   = inst;
        end
    endfunction

    // Task kiểm tra kết quả
    task check_result;
        input [31:0] expected_alu;
        input [31:0] expected_pc;
        input [8*50:1] test_name;
        begin
            #1;
            if (ALUResult === expected_alu && PC === expected_pc) begin
                $display("[PASS] %s", test_name);
                $display("       ALU=%h, PC=%h", ALUResult, PC);
                passed = passed + 1;
            end else begin
                $display("[FAIL] %s", test_name);
                $display("       ALU: Exp=%h Got=%h", expected_alu, ALUResult);
                $display("       PC:  Exp=%h Got=%h", expected_pc, PC);
                failed = failed + 1;
            end
        end
    endtask

    // ===== Testbench chính =====
    initial begin
        $display("=== Bat dau Test Datapath ===\n");
        
        // Khởi tạo
        rst = 1;
        Instruction = 0;
        ReadData = 0;
        RegWrite = 0;
        ALUSrc = 0;
        MemToReg = 0;
        PCSrc = 2'b00;
        ALUControl = 4'b0000;
        JALRSrc   = 0;
        
        // Reset
        @(posedge clk);
        @(posedge clk);
        rst = 0;
        @(posedge clk);

        // ==========================================
        // Test 1: PC Increment (PC + 4)
        // ==========================================
        $display("--- Test 1: PC Increment ---");
        PCSrc = 2'b00;
        @(posedge clk);
        if (PC === 32'h00000004) begin
            $display("[PASS] PC incremented to 0x00000004");
            passed = passed + 1;
        end else begin
            $display("[FAIL] PC: Expected=0x00000004, Got=%h", PC);
            failed = failed + 1;
        end

        // ==========================================
        // Test 2: R-Type ADD (x1 = x2 + x3)
        // ==========================================
        $display("\n--- Test 2: R-Type ADD ---");
        
        // ADDI x2, x0, 10 (x2 = 10)
        Instruction = make_i_type(7'b0010011, 5'd2, 3'b000, 5'd0, 12'd10);
        RegWrite = 1;
        ALUSrc = 1;
        ALUControl = 4'b0000;
        JALRSrc   = 0;
        @(posedge clk);
        
        // ADDI x3, x0, 20 (x3 = 20)
        Instruction = make_i_type(7'b0010011, 5'd3, 3'b000, 5'd0, 12'd20);
        @(posedge clk);
        
        // ADD x1, x2, x3 (x1 = 30)
        Instruction = make_r_type(7'b0110011, 5'd1, 3'b000, 5'd2, 5'd3, 7'b0000000);
        ALUSrc = 0;
        @(posedge clk);
        
        if (ALUResult === 32'd30) begin
            $display("[PASS] ADD: x1 = x2 + x3 = 30");
            $display("       ALUResult = %h", ALUResult);
            passed = passed + 1;
        end else begin
            $display("[FAIL] ADD: Expected=30, Got=%h", ALUResult);
            failed = failed + 1;
        end

        // ==========================================
        // Test 3: I-Type ADDI (x4 = x2 + 5)
        // ==========================================
        $display("\n--- Test 3: I-Type ADDI ---");
        
        Instruction = make_i_type(7'b0010011, 5'd4, 3'b000, 5'd2, 12'd5);
        ALUSrc = 1;
        ALUControl = 4'b0000;
        JALRSrc   = 0;
        @(posedge clk);
        
        if (ALUResult === 32'd15) begin
            $display("[PASS] ADDI: x4 = x2 + 5 = 15");
            $display("       ALUResult = %h", ALUResult);
            passed = passed + 1;
        end else begin
            $display("[FAIL] ADDI: Expected=15, Got=%h", ALUResult);
            failed = failed + 1;
        end

        // ==========================================
        // Test 4: Immediate Generator (I-Type)
        // ==========================================
        $display("\n--- Test 4: Immediate Generator ---");
        
        // ADDI x5, x0, -10
        Instruction = make_i_type(7'b0010011, 5'd5, 3'b000, 5'd0, 12'hFF6);
        ALUSrc = 1;
        ALUControl = 4'b0000;
        JALRSrc   = 0;
        @(posedge clk);
        @(posedge clk);
        
        // Đọc x5
        Instruction = make_r_type(7'b0110011, 5'd6, 3'b000, 5'd5, 5'd0, 7'b0000000);
        ALUSrc = 0;
        @(posedge clk);
        
        if (ALUResult === 32'hFFFFFFF6) begin
            $display("[PASS] Negative immediate: -10 = 0xFFFFFFF6");
            $display("       ALUResult = %h", ALUResult);
            passed = passed + 1;
        end else begin
            $display("[FAIL] Negative immediate: Expected=0xFFFFFFF6, Got=%h", ALUResult);
            failed = failed + 1;
        end

        // ==========================================
        // Test 5: Register x0 is always 0
        // ==========================================
        $display("\n--- Test 5: Register x0 Protection ---");
        
        // Cố ghi vào x0
        Instruction = make_i_type(7'b0010011, 5'd0, 3'b000, 5'd0, 12'd100);
        ALUSrc = 1;
        ALUControl = 4'b0000;
        JALRSrc   = 0;
        RegWrite = 1;
        @(posedge clk);
        
        // Đọc x0
        Instruction = make_r_type(7'b0110011, 5'd7, 3'b000, 5'd0, 5'd0, 7'b0000000);
        ALUSrc = 0;
        @(posedge clk);
        
        if (ALUResult === 32'd0) begin
            $display("[PASS] x0 protection: x0 = 0");
            $display("       ALUResult = %h", ALUResult);
            passed = passed + 1;
        end else begin
            $display("[FAIL] x0 should be 0, Got=%h", ALUResult);
            failed = failed + 1;
        end

        // ==========================================
        // Test 6: SUB Operation
        // ==========================================
        $display("\n--- Test 6: SUB Operation ---");
        
        // SUB x8, x2, x3
        Instruction = make_r_type(7'b0110011, 5'd8, 3'b000, 5'd2, 5'd3, 7'b0100000);
        ALUSrc = 0;
        ALUControl = 4'b0001;
        @(posedge clk);
        
        if (ALUResult === 32'hFFFFFFF6) begin
            $display("[PASS] SUB: x8 = x2 - x3 = -10");
            $display("       ALUResult = %h", ALUResult);
            passed = passed + 1;
        end else begin
            $display("[FAIL] SUB: Expected=0xFFFFFFF6, Got=%h", ALUResult);
            failed = failed + 1;
        end

        // ==========================================
        // Test 7: Zero Flag for BEQ
        // ==========================================
        $display("\n--- Test 7: Zero Flag ---");
        
        // SUB x9, x2, x2
        Instruction = make_r_type(7'b0110011, 5'd9, 3'b000, 5'd2, 5'd2, 7'b0100000);
        ALUSrc = 0;
        ALUControl = 4'b0001;
        @(posedge clk);
        #1;
        
        if (Zero === 1'b1 && ALUResult === 32'd0) begin
            $display("[PASS] Zero flag set when result = 0");
            $display("       Zero = %b, ALUResult = %h", Zero, ALUResult);
            passed = passed + 1;
        end else begin
            $display("[FAIL] Zero flag should be 1");
            $display("       Zero = %b, ALUResult = %h", Zero, ALUResult);
            failed = failed + 1;
        end

        // ==========================================
        // Test 8: PC Branch (BEQ x2,x3,+8)
        // ==========================================
        $display("\n--- Test 8: PC Branch ---");
        
        // Lưu PC hiện tại TRƯỚC KHI load instruction branch
        #1;
        old_pc = PC;
        $display("       PC before branch instruction = %h", old_pc);
        
        // Load BEQ instruction và set PCSrc CÙNG LÚC (trước clock)
        Instruction = make_b_type(3'b000, 5'd2, 5'd3, 13'd8);
        PCSrc = 2'b01;  // branch taken
        
        // Clock để thực thi branch
        @(posedge clk);
        #1;
        
        $display("       PC after branch = %h", PC);
        $display("       Expected PC = %h (old_pc + 8)", old_pc + 32'd8);
        
        if (PC === old_pc + 32'd8) begin
            $display("[PASS] Branch: PC jumped by offset +8");
            $display("       Old PC = %h, New PC = %h", old_pc, PC);
            passed = passed + 1;
        end else begin
            $display("[FAIL] Branch PC incorrect");
            $display("       Expected = %h, Got = %h", old_pc + 32'd8, PC);
            failed = failed + 1;
        end

        // Reset PCSrc
        PCSrc = 2'b00;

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

    // Dump waveform
    initial begin
        $dumpfile("datapath_waveform.vcd");
        $dumpvars(0, Datapath_tb);
    end

endmodule