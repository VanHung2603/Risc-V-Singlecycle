`timescale 1ns/1ps

// Testbench cho module ControlUnit
module ControlUnit_tb;

    // Khai báo tín hiệu
    reg  [6:0] Opcode;
    reg  [2:0] Funct3;
    reg        Funct7;
    reg        Zero;
    wire       RegWrite;
    wire [3:0] ALUControl;
    wire       ALUSrc;
    wire       MemRead;
    wire       MemWrite;
    wire       MemToReg;
    wire       Branch;
    wire       Jump;
    wire [1:0] PCSrc;

    // Khởi tạo module ControlUnit
    ControlUnit uut (
        .Opcode(Opcode),
        .Funct3(Funct3),
        .Funct7(Funct7),
        .Zero(Zero),
        .RegWrite(RegWrite),
        .ALUControl(ALUControl),
        .ALUSrc(ALUSrc),
        .MemRead(MemRead),
        .MemWrite(MemWrite),
        .MemToReg(MemToReg),
        .Branch(Branch),
        .Jump(Jump),
        .PCSrc(PCSrc)
    );

    // Định nghĩa opcodes (giống trong ControlUnit.v)
    localparam OP_R_TYPE  = 7'b0110011;
    localparam OP_I_TYPE  = 7'b0010011;
    localparam OP_LOAD    = 7'b0000011;
    localparam OP_STORE   = 7'b0100011;
    localparam OP_BRANCH  = 7'b1100011;
    localparam OP_JAL     = 7'b1101111;
    localparam OP_JALR    = 7'b1100111;
    localparam OP_LUI     = 7'b0110111;
    localparam OP_AUIPC   = 7'b0010111;

    // Định nghĩa funct3 codes
    localparam F3_ADD_SUB = 3'b000;
    localparam F3_SLL     = 3'b001;
    localparam F3_SLT     = 3'b010;
    localparam F3_SLTU    = 3'b011;
    localparam F3_XOR     = 3'b100;
    localparam F3_SRL_SRA = 3'b101;
    localparam F3_OR      = 3'b110;
    localparam F3_AND     = 3'b111;
    localparam F3_BEQ     = 3'b000;
    localparam F3_BNE     = 3'b001;

    // Định nghĩa ALU control codes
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

    // Task kiểm tra tín hiệu điều khiển
    task check_control;
        input        exp_RegWrite;
        input [3:0]  exp_ALUControl;
        input        exp_ALUSrc;
        input        exp_MemRead;
        input        exp_MemWrite;
        input        exp_MemToReg;
        input        exp_Branch;
        input        exp_Jump;
        input [1:0]  exp_PCSrc;
        input [8*50:1] test_name;
        begin
            #1; // Chờ tín hiệu ổn định
            
            if (RegWrite === exp_RegWrite &&
                ALUControl === exp_ALUControl &&
                ALUSrc === exp_ALUSrc &&
                MemRead === exp_MemRead &&
                MemWrite === exp_MemWrite &&
                MemToReg === exp_MemToReg &&
                Branch === exp_Branch &&
                Jump === exp_Jump &&
                PCSrc === exp_PCSrc) begin
                $display("[PASS] %s", test_name);
                passed = passed + 1;
            end else begin
                $display("[FAIL] %s", test_name);
                $display("  RegWrite:   Exp=%b Got=%b", exp_RegWrite, RegWrite);
                $display("  ALUControl: Exp=%b Got=%b", exp_ALUControl, ALUControl);
                $display("  ALUSrc:     Exp=%b Got=%b", exp_ALUSrc, ALUSrc);
                $display("  MemRead:    Exp=%b Got=%b", exp_MemRead, MemRead);
                $display("  MemWrite:   Exp=%b Got=%b", exp_MemWrite, MemWrite);
                $display("  MemToReg:   Exp=%b Got=%b", exp_MemToReg, MemToReg);
                $display("  Branch:     Exp=%b Got=%b", exp_Branch, Branch);
                $display("  Jump:       Exp=%b Got=%b", exp_Jump, Jump);
                $display("  PCSrc:      Exp=%b Got=%b", exp_PCSrc, PCSrc);
                failed = failed + 1;
            end
        end
    endtask

    // Testbench chính
    initial begin
        $display("=== Bat dau Test Control Unit ===\n");
        
        // Khởi tạo
        Opcode = 0;
        Funct3 = 0;
        Funct7 = 0;
        Zero = 0;

        // ==========================================
        // Test R-TYPE Instructions
        // ==========================================
        $display("--- Test R-TYPE Instructions ---");
        
        // ADD
        Opcode = OP_R_TYPE; Funct3 = F3_ADD_SUB; Funct7 = 0;
        check_control(1, ALU_ADD, 0, 0, 0, 0, 0, 0, 2'b00, "R-TYPE: ADD");
        
        // SUB
        Opcode = OP_R_TYPE; Funct3 = F3_ADD_SUB; Funct7 = 1;
        check_control(1, ALU_SUB, 0, 0, 0, 0, 0, 0, 2'b00, "R-TYPE: SUB");
        
        // AND
        Opcode = OP_R_TYPE; Funct3 = F3_AND; Funct7 = 0;
        check_control(1, ALU_AND, 0, 0, 0, 0, 0, 0, 2'b00, "R-TYPE: AND");
        
        // OR
        Opcode = OP_R_TYPE; Funct3 = F3_OR; Funct7 = 0;
        check_control(1, ALU_OR, 0, 0, 0, 0, 0, 0, 2'b00, "R-TYPE: OR");
        
        // XOR
        Opcode = OP_R_TYPE; Funct3 = F3_XOR; Funct7 = 0;
        check_control(1, ALU_XOR, 0, 0, 0, 0, 0, 0, 2'b00, "R-TYPE: XOR");
        
        // SLT
        Opcode = OP_R_TYPE; Funct3 = F3_SLT; Funct7 = 0;
        check_control(1, ALU_SLT, 0, 0, 0, 0, 0, 0, 2'b00, "R-TYPE: SLT");
        
        // SLTU
        Opcode = OP_R_TYPE; Funct3 = F3_SLTU; Funct7 = 0;
        check_control(1, ALU_SLTU, 0, 0, 0, 0, 0, 0, 2'b00, "R-TYPE: SLTU");

        // ==========================================
        // Test I-TYPE Instructions
        // ==========================================
        $display("\n--- Test I-TYPE Instructions ---");
        
        // ADDI
        Opcode = OP_I_TYPE; Funct3 = F3_ADD_SUB; Funct7 = 0;
        check_control(1, ALU_ADD, 1, 0, 0, 0, 0, 0, 2'b00, "I-TYPE: ADDI");
        
        // ANDI
        Opcode = OP_I_TYPE; Funct3 = F3_AND; Funct7 = 0;
        check_control(1, ALU_AND, 1, 0, 0, 0, 0, 0, 2'b00, "I-TYPE: ANDI");
        
        // ORI
        Opcode = OP_I_TYPE; Funct3 = F3_OR; Funct7 = 0;
        check_control(1, ALU_OR, 1, 0, 0, 0, 0, 0, 2'b00, "I-TYPE: ORI");
        
        // XORI
        Opcode = OP_I_TYPE; Funct3 = F3_XOR; Funct7 = 0;
        check_control(1, ALU_XOR, 1, 0, 0, 0, 0, 0, 2'b00, "I-TYPE: XORI");

        // ==========================================
        // Test LOAD Instruction
        // ==========================================
        $display("\n--- Test LOAD Instruction ---");
        Opcode = OP_LOAD; Funct3 = 3'b010; Funct7 = 0;
        check_control(1, ALU_ADD, 1, 1, 0, 1, 0, 0, 2'b00, "LOAD: LW");

        // ==========================================
        // Test STORE Instruction
        // ==========================================
        $display("\n--- Test STORE Instruction ---");
        Opcode = OP_STORE; Funct3 = 3'b010; Funct7 = 0;
        check_control(0, ALU_ADD, 1, 0, 1, 0, 0, 0, 2'b00, "STORE: SW");

        // ==========================================
        // Test BRANCH Instructions
        // ==========================================
        $display("\n--- Test BRANCH Instructions ---");
        
        // BEQ (Zero = 1, nhánh thực hiện)
        Opcode = OP_BRANCH; Funct3 = F3_BEQ; Funct7 = 0; Zero = 1;
        check_control(0, ALU_SUB, 0, 0, 0, 0, 1, 0, 2'b01, "BRANCH: BEQ (taken)");
        
        // BEQ (Zero = 0, nhánh không thực hiện)
        Opcode = OP_BRANCH; Funct3 = F3_BEQ; Funct7 = 0; Zero = 0;
        check_control(0, ALU_SUB, 0, 0, 0, 0, 1, 0, 2'b00, "BRANCH: BEQ (not taken)");
        
        // BNE (Zero = 0, nhánh thực hiện)
        Opcode = OP_BRANCH; Funct3 = F3_BNE; Funct7 = 0; Zero = 0;
        check_control(0, ALU_SUB, 0, 0, 0, 0, 1, 0, 2'b01, "BRANCH: BNE (taken)");
        
        // BNE (Zero = 1, nhánh không thực hiện)
        Opcode = OP_BRANCH; Funct3 = F3_BNE; Funct7 = 0; Zero = 1;
        check_control(0, ALU_SUB, 0, 0, 0, 0, 1, 0, 2'b00, "BRANCH: BNE (not taken)");

        // ==========================================
        // Test JUMP Instructions
        // ==========================================
        $display("\n--- Test JUMP Instructions ---");
        
        // JAL
        Opcode = OP_JAL; Funct3 = 0; Funct7 = 0;
        check_control(1, ALU_ADD, 0, 0, 0, 0, 0, 1, 2'b10, "JUMP: JAL");
        
        // JALR
        Opcode = OP_JALR; Funct3 = 0; Funct7 = 0;
        check_control(1, ALU_ADD, 1, 0, 0, 0, 0, 1, 2'b11, "JUMP: JALR");

        // ==========================================
        // Test Upper Immediate Instructions
        // ==========================================
        $display("\n--- Test Upper Immediate Instructions ---");
        
        // LUI
        Opcode = OP_LUI; Funct3 = 0; Funct7 = 0;
        check_control(1, ALU_ADD, 1, 0, 0, 0, 0, 0, 2'b00, "UPPER: LUI");
        
        // AUIPC
        Opcode = OP_AUIPC; Funct3 = 0; Funct7 = 0;
        check_control(1, ALU_ADD, 1, 0, 0, 0, 0, 0, 2'b00, "UPPER: AUIPC");

        // ==========================================
        // Test Invalid Opcode
        // ==========================================
        $display("\n--- Test Invalid Opcode ---");
        Opcode = 7'b1111111; Funct3 = 0; Funct7 = 0;
        check_control(0, ALU_ADD, 0, 0, 0, 0, 0, 0, 2'b00, "INVALID: Unknown opcode");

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
        
        $finish;
    end

    // Dump waveform
    initial begin
        $dumpfile("controlunit_waveform.vcd");
        $dumpvars(0, ControlUnit_tb);
    end

endmodule