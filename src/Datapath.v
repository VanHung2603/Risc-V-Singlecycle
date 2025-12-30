// Datapath.v - Datapath for PicoRV32
// Tích hợp ALU, RegFile, PC, ImmGen, và các MUX
// Đây là phần "phần cứng" thực thi lệnh

module Datapath (
    // Clock và Reset
    input  wire        clk,
    input  wire        rst,
    
    // Từ Instruction Memory
    input  wire [31:0] Instruction,
    
    // Từ Data Memory
    input  wire [31:0] ReadData,
    
    // Tín hiệu điều khiển từ Control Unit
    input  wire        RegWrite,
    input  wire        ALUSrc,
    input  wire        MemToReg,
    input  wire        JALRSrc,      // THÊM: Signal cho JAL/JALR
    input  wire [1:0]  PCSrc,
    input  wire [3:0]  ALUControl,
    
    // Outputs đến Control Unit
    output wire [6:0]  Opcode,
    output wire [2:0]  Funct3,
    output wire [6:0] Funct7,
    output wire        Zero,
    
    // Outputs đến Memory
    output wire [31:0] PC,
    output wire [31:0] ALUResult,
    output wire [31:0] WriteData
);

    // ============================================
    // Internal Signals
    // ============================================
    
    // Program Counter
    reg  [31:0] PC_reg;
    wire [31:0] PC_next;
    wire [31:0] PC_plus_4;
    wire [31:0] PC_branch;
    wire [31:0] PC_jump;
    
    // Instruction Fields
    wire [4:0]  rs1_addr;
    wire [4:0]  rs2_addr;
    wire [4:0]  rd_addr;
    
    // Register File Signals
    wire [31:0] rs1_data;
    wire [31:0] rs2_data;
    wire [31:0] rd_data;
    
    // Immediate Generator
    wire [31:0] imm;
    
    // ALU Signals
    wire [31:0] alu_operand_b;
    
    // ============================================
    // Instruction Decode
    // ============================================
    assign Opcode   = Instruction[6:0];
    assign Funct3   = Instruction[14:12];
    assign Funct7 = Instruction[31:25];
    assign rs1_addr = Instruction[19:15];
    assign rs2_addr = Instruction[24:20];
    assign rd_addr  = Instruction[11:7];
    
    // ============================================
    // Program Counter Logic
    // ============================================
    assign PC = PC_reg;
    assign PC_plus_4 = PC_reg + 32'd4;
    assign PC_branch = PC_reg + imm;
    assign PC_jump   = rs1_data + imm;  // JALR uses rs1 + imm
    
    // MUX chọn PC tiếp theo
    assign PC_next = (PCSrc == 2'b00) ? PC_plus_4 :  // PC + 4 (normal)
                     (PCSrc == 2'b01) ? PC_branch :   // Branch target
                     (PCSrc == 2'b10) ? PC_branch :   // JAL target (PC + imm)
                     (PCSrc == 2'b11) ? PC_jump :     // JALR target (rs1 + imm)
                                        PC_plus_4;
    
    // PC Register (synchronous)
    always @(posedge clk) begin
        if (rst)
            PC_reg <= 32'h0000_0000;  // Reset PC về 0
        else
            PC_reg <= PC_next;
    end
    
    // ============================================
    // Immediate Generator
    // ============================================
    ImmGen imm_gen (
        .Instruction(Instruction),
        .ImmOut(imm)
    );
    
    // ============================================
    // Register File
    // ============================================
    RegFile reg_file (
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
    
    // ============================================
    // SỬA CHÍNH: MUX chọn dữ liệu ghi vào RegFile
    // ============================================
    // Priority: JAL/JALR > Load > ALU
    assign rd_data = JALRSrc ? PC_plus_4 :     // JAL/JALR: ghi PC+4
                     MemToReg ? ReadData :      // Load: ghi data từ memory
                     ALUResult;                 // Default: ghi ALU result
    
    // ============================================
    // ALU
    // ============================================
    
    // MUX chọn toán hạng B của ALU (rs2 hoặc immediate)
    assign alu_operand_b = ALUSrc ? imm : rs2_data;
    
    ALU alu (
        .A(rs1_data),
        .B(alu_operand_b),
        .ALUControl(ALUControl),
        .Result(ALUResult),
        .Zero(Zero)
    );
    
    // ============================================
    // Data Memory Interface
    // ============================================
    assign WriteData = rs2_data;  // Dữ liệu từ rs2 để ghi vào memory (SW)

endmodule


// ============================================
// Immediate Generator Module
// ============================================
module ImmGen (
    input  wire [31:0] Instruction,
    output reg  [31:0] ImmOut
);

    wire [6:0] opcode;
    assign opcode = Instruction[6:0];
    
    // Định nghĩa opcodes
    localparam OP_I_TYPE  = 7'b0010011;  // I-type ALU
    localparam OP_LOAD    = 7'b0000011;  // Load
    localparam OP_JALR    = 7'b1100111;  // JALR
    localparam OP_STORE   = 7'b0100011;  // Store
    localparam OP_BRANCH  = 7'b1100011;  // Branch
    localparam OP_JAL     = 7'b1101111;  // JAL
    localparam OP_LUI     = 7'b0110111;  // LUI
    localparam OP_AUIPC   = 7'b0010111;  // AUIPC
    
    always @(*) begin
        case (opcode)
            // I-Type: imm[11:0] = Instruction[31:20]
            OP_I_TYPE, OP_LOAD, OP_JALR: begin
                ImmOut = {{20{Instruction[31]}}, Instruction[31:20]};
            end
            
            // S-Type: imm[11:0] = {Instruction[31:25], Instruction[11:7]}
            OP_STORE: begin
                ImmOut = {{20{Instruction[31]}}, Instruction[31:25], Instruction[11:7]};
            end
            
            // B-Type: imm[12:0] = {Instruction[31], Instruction[7], Instruction[30:25], Instruction[11:8], 1'b0}
            OP_BRANCH: begin
                ImmOut = {{19{Instruction[31]}}, Instruction[31], Instruction[7], 
                          Instruction[30:25], Instruction[11:8], 1'b0};
            end
            
            // J-Type (JAL): imm[20:0] = {Instruction[31], Instruction[19:12], Instruction[20], Instruction[30:21], 1'b0}
            OP_JAL: begin
                ImmOut = {{11{Instruction[31]}}, Instruction[31], Instruction[19:12], 
                          Instruction[20], Instruction[30:21], 1'b0};
            end
            
            // U-Type (LUI, AUIPC): imm[31:12] = Instruction[31:12], imm[11:0] = 0
            OP_LUI, OP_AUIPC: begin
                ImmOut = {Instruction[31:12], 12'b0};
            end
            
            default: begin
                ImmOut = 32'b0;
            end
        endcase
    end

endmodule