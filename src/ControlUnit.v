// ControlUnit.v - Control Unit for PicoRV32
// Giải mã opcode và tạo tín hiệu điều khiển cho datapath
// Hỗ trợ các lệnh RV32I cơ bản

module ControlUnit (
    // Inputs từ Instruction
    input  wire [6:0] Opcode,      // Instruction[6:0]
    input  wire [2:0] Funct3,      // Instruction[14:12]
    input wire [6:0] Funct7,      // Instruction[30] (bit 30)
    input  wire       Zero,        // Từ ALU (cho branch)
    
    // Outputs điều khiển
    output reg        RegWrite,    // Cho phép ghi RegFile
    output reg  [3:0] ALUControl,  // Điều khiển ALU
    output reg        ALUSrc,      // Chọn toán hạng 2 ALU (0=rs2, 1=imm)
    output reg        MemRead,     // Cho phép đọc memory
    output reg        MemWrite,    // Cho phép ghi memory
    output reg        MemToReg,    // Chọn dữ liệu ghi RegFile (0=ALU, 1=Mem)
    output reg        Branch,      // Lệnh branch
    output reg        Jump,        // Lệnh jump
    output reg        JALRSrc,     // THÊM: Chọn PC+4 cho JAL/JALR
    output reg  [1:0] PCSrc        // Chọn PC tiếp theo
);

    // ============================================
    // Định nghĩa các OPCODE trong RV32I
    // ============================================
    localparam OP_R_TYPE  = 7'b0110011;  // R-type: ADD, SUB, AND, OR, XOR, SLL, SRL, SRA, SLT, SLTU
    localparam OP_I_TYPE  = 7'b0010011;  // I-type: ADDI, ANDI, ORI, XORI, SLTI, SLTIU, SLLI, SRLI, SRAI
    localparam OP_LOAD    = 7'b0000011;  // Load: LW, LH, LB, LHU, LBU
    localparam OP_STORE   = 7'b0100011;  // Store: SW, SH, SB
    localparam OP_BRANCH  = 7'b1100011;  // Branch: BEQ, BNE
    localparam OP_JAL     = 7'b1101111;  // JAL (Jump and Link)
    localparam OP_JALR    = 7'b1100111;  // JALR (Jump and Link Register)
    localparam OP_LUI     = 7'b0110111;  // LUI (Load Upper Immediate)
    localparam OP_AUIPC   = 7'b0010111;  // AUIPC (Add Upper Immediate to PC)

    // ============================================
    // Định nghĩa các Funct3 codes
    // ============================================
    localparam F3_ADD_SUB = 3'b000;  // ADD/SUB/ADDI
    localparam F3_SLL     = 3'b001;  // SLL/SLLI
    localparam F3_SLT     = 3'b010;  // SLT/SLTI
    localparam F3_SLTU    = 3'b011;  // SLTU/SLTIU
    localparam F3_XOR     = 3'b100;  // XOR/XORI
    localparam F3_SRL_SRA = 3'b101;  // SRL/SRA/SRLI/SRAI
    localparam F3_OR      = 3'b110;  // OR/ORI
    localparam F3_AND     = 3'b111;  // AND/ANDI
    
    localparam F3_BEQ     = 3'b000;  // BEQ
    localparam F3_BNE     = 3'b001;  // BNE

    // ============================================
    // Định nghĩa ALU Control codes (giống ALU.v)
    // ============================================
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

    // ============================================
    // Logic tổ hợp tạo tín hiệu điều khiển
    // ============================================
    always @(*) begin
        // Giá trị mặc định (tránh latch)
        RegWrite   = 0;
        ALUControl = ALU_ADD;
        ALUSrc     = 0;
        MemRead    = 0;
        MemWrite   = 0;
        MemToReg   = 0;
        Branch     = 0;
        Jump       = 0;
        JALRSrc    = 0;      // THÊM: Mặc định không phải JAL/JALR
        PCSrc      = 2'b00;  // PC+4 mặc định

        case (Opcode)
            // ========================================
            // R-TYPE: Phép toán thanh ghi-thanh ghi
            // ========================================
            OP_R_TYPE: begin
                RegWrite = 1;
                ALUSrc   = 0;  // Toán hạng 2 từ rs2
                MemToReg = 0;  // Ghi kết quả ALU vào rd
                JALRSrc  = 0;  // THÊM
                
                case (Funct3)
                    F3_ADD_SUB: ALUControl = (Funct7 == 7'b0100000) ? ALU_SUB : ALU_ADD;
                    F3_AND:     ALUControl = ALU_AND;
                    F3_OR:      ALUControl = ALU_OR;
                    F3_XOR:     ALUControl = ALU_XOR;
                    F3_SLT:     ALUControl = ALU_SLT;
                    F3_SLTU:    ALUControl = ALU_SLTU;
                    F3_SLL:     ALUControl = ALU_SLL;
                    F3_SRL_SRA: ALUControl = (Funct7 == 7'b0100000) ? ALU_SRA : ALU_SRL;
                    default:    ALUControl = ALU_ADD;
                endcase
            end

            // ========================================
            // I-TYPE: Phép toán thanh ghi-immediate
            // ========================================
            OP_I_TYPE: begin
                RegWrite = 1;
                ALUSrc   = 1;  // Toán hạng 2 từ immediate
                MemToReg = 0;  // Ghi kết quả ALU vào rd
                JALRSrc  = 0;  // THÊM
                
                case (Funct3)
                    F3_ADD_SUB: ALUControl = ALU_ADD;  // ADDI
                    F3_AND:     ALUControl = ALU_AND;  // ANDI
                    F3_OR:      ALUControl = ALU_OR;   // ORI
                    F3_XOR:     ALUControl = ALU_XOR;  // XORI
                    F3_SLT:     ALUControl = ALU_SLT;  // SLTI
                    F3_SLTU:    ALUControl = ALU_SLTU; // SLTIU
                    F3_SLL:     ALUControl = ALU_SLL;  // SLLI
                    F3_SRL_SRA: ALUControl = (Funct7 == 7'b0100000) ? ALU_SRA : ALU_SRL;
                    default:    ALUControl = ALU_ADD;
                endcase
            end

            // ========================================
            // LOAD: Đọc từ memory
            // ========================================
            OP_LOAD: begin
                RegWrite   = 1;
                ALUSrc     = 1;      // Địa chỉ = rs1 + offset
                ALUControl = ALU_ADD;
                MemRead    = 1;
                MemToReg   = 1;      // Ghi dữ liệu từ memory vào rd
                JALRSrc    = 0;      // THÊM
            end

            // ========================================
            // STORE: Ghi vào memory
            // ========================================
            OP_STORE: begin
                RegWrite   = 0;      // Không ghi RegFile
                ALUSrc     = 1;      // Địa chỉ = rs1 + offset
                ALUControl = ALU_ADD;
                MemWrite   = 1;
                JALRSrc    = 0;      // THÊM
            end

            // ========================================
            // BRANCH: Rẽ nhánh có điều kiện
            // ========================================
            OP_BRANCH: begin
                RegWrite   = 0;
                ALUSrc     = 0;      // So sánh rs1 và rs2
                Branch     = 1;
                JALRSrc    = 0;      // THÊM
                
                case (Funct3)
                    F3_BEQ: begin
                        ALUControl = ALU_SUB;  // BEQ: rs1 == rs2
                        PCSrc = (Zero == 1) ? 2'b01 : 2'b00;
                    end
                    F3_BNE: begin
                        ALUControl = ALU_SUB;  // BNE: rs1 != rs2
                        PCSrc = (Zero == 0) ? 2'b01 : 2'b00;
                    end
                    default: begin
                        ALUControl = ALU_SUB;
                        PCSrc = 2'b00;
                    end
                endcase
            end

            // ========================================
            // JAL: Jump and Link
            // ========================================
            OP_JAL: begin
                RegWrite   = 1;      // Lưu PC+4 vào rd
                Jump       = 1;
                JALRSrc    = 1;      // THÊM: Chọn PC+4 làm dữ liệu ghi
                PCSrc      = 2'b10;  // PC = PC + imm
                ALUControl = ALU_ADD;
            end

            // ========================================
            // JALR: Jump and Link Register
            // ========================================
            OP_JALR: begin
                RegWrite   = 1;      // Lưu PC+4 vào rd
                Jump       = 1;
                ALUSrc     = 1;      // PC = rs1 + imm
                JALRSrc    = 1;      // THÊM: Chọn PC+4 làm dữ liệu ghi
                PCSrc      = 2'b11;
                ALUControl = ALU_ADD;
            end

            // ========================================
            // LUI: Load Upper Immediate
            // ========================================
            OP_LUI: begin
                RegWrite   = 1;
                ALUSrc     = 1;
                ALUControl = ALU_ADD;  // rd = imm (upper 20 bits)
                MemToReg   = 0;
                JALRSrc    = 0;        // THÊM
            end

            // ========================================
            // AUIPC: Add Upper Immediate to PC
            // ========================================
            OP_AUIPC: begin
                RegWrite   = 1;
                ALUSrc     = 1;
                ALUControl = ALU_ADD;  // rd = PC + imm
                MemToReg   = 0;
                JALRSrc    = 0;        // THÊM
            end

            // ========================================
            // Default: NOP (không làm gì)
            // ========================================
            default: begin
                RegWrite   = 0;
                ALUControl = ALU_ADD;
                ALUSrc     = 0;
                MemRead    = 0;
                MemWrite   = 0;
                MemToReg   = 0;
                Branch     = 0;
                Jump       = 0;
                JALRSrc    = 0;      // THÊM
                PCSrc      = 2'b00;
            end
        endcase
    end

endmodule