// ALU.v - Arithmetic Logic Unit for PicoRV32
// Hỗ trợ đầy đủ các phép toán trong tập lệnh RV32I

module ALU (
    input  wire [31:0] A,           // Toán hạng 1 (rs1)
    input  wire [31:0] B,           // Toán hạng 2 (rs2 hoặc imm)
    input  wire [3:0]  ALUControl,  // Tín hiệu điều khiển
    output reg  [31:0] Result,      // Kết quả phép toán
    output wire        Zero         // Cờ zero (cho branch)
);

    // Định nghĩa các mã điều khiển ALU
    localparam ALU_ADD  = 4'b0000;  // Cộng
    localparam ALU_SUB  = 4'b0001;  // Trừ
    localparam ALU_AND  = 4'b0010;  // AND logic
    localparam ALU_OR   = 4'b0011;  // OR logic
    localparam ALU_XOR  = 4'b0100;  // XOR logic
    localparam ALU_SLT  = 4'b0101;  // Set Less Than (signed)
    localparam ALU_SLTU = 4'b0110;  // Set Less Than Unsigned
    localparam ALU_SLL  = 4'b0111;  // Shift Left Logical
    localparam ALU_SRL  = 4'b1000;  // Shift Right Logical
    localparam ALU_SRA  = 4'b1001;  // Shift Right Arithmetic

    // Cờ Zero: bật lên khi Result = 0 (dùng cho BEQ)
    assign Zero = (Result == 32'b0);

    // Logic tổ hợp cho ALU
    always @(*) begin
        case (ALUControl)
            ALU_ADD:  Result = A + B;
            ALU_SUB:  Result = A - B;
            ALU_AND:  Result = A & B;
            ALU_OR:   Result = A | B;
            ALU_XOR:  Result = A ^ B;
            
            // So sánh có dấu: A < B
            ALU_SLT:  Result = ($signed(A) < $signed(B)) ? 32'b1 : 32'b0;
            
            // So sánh không dấu: A < B
            ALU_SLTU: Result = (A < B) ? 32'b1 : 32'b0;
            
            // Dịch trái logic (chỉ dùng 5 bit thấp của B)
            ALU_SLL:  Result = A << B[4:0];
            
            // Dịch phải logic (chỉ dùng 5 bit thấp của B)
            ALU_SRL:  Result = A >> B[4:0];
            
            // Dịch phải số học (giữ dấu)
            ALU_SRA:  Result = $signed(A) >>> B[4:0];
            
            default:  Result = 32'b0;
        endcase
    end

endmodule