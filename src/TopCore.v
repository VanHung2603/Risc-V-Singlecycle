`timescale 1ns/1ps

//==================================================
// TopCore (ĐÃ TÁCH IMEM / DMEM)
//==================================================
module TopCore (
  input  wire        clk,
  input  wire        rst,

  // =============================
  // Instruction Memory interface
  // =============================
  output wire [31:0] instr_addr,   // gửi PC ra ngoài
  input  wire [31:0] instr_rdata,  // dữ liệu instruction từ IMEM

  // =============================
  // Data Memory interface
  // =============================
  output wire        mem_we,
  output wire        mem_re,
  output wire [31:0] mem_addr,
  output wire [31:0] mem_wdata,
  input  wire [31:0] mem_rdata,

`ifndef ASIC_BUILD
  // Debug dành cho mô phỏng
  output wire [31:0] debug_pc,
  output wire        debug_reg_write,
  output wire [4:0]  debug_rd_addr,
  output wire [31:0] debug_rd_data,
  output wire [31:0] debug_alu_result
`endif
);

  // ===== Wires giữa các khối =====
  wire        RegWrite;
  wire        ALUSrc;
  wire        MemToReg;
  wire        MemRead;
  wire        MemWrite;
  wire [1:0]  PCSrc;
  wire [3:0]  ALUControl;
  wire        JALRSrc;

  wire [6:0]  Opcode;
  wire [2:0]  Funct3;
  wire [6:0] Funct7;   // 7-bit
  wire        Zero;

  wire [31:0] WriteData;
  wire [31:0] ALUResult;
  wire [31:0] PC;

  //========================
  // Instruction source
  //========================
  wire [31:0] Instruction;

`ifdef ASIC_BUILD
  // DÙNG IMEM NHÚNG KHI BUILD ASIC
  IMem_small #(.DEPTH_WORDS(256)) imem (
    .addr (PC),
    .rdata(Instruction)
  );
`else
  // Mô phỏng: lấy từ cổng instr_rdata
  assign Instruction = instr_rdata;
`endif

  //======================================
  // Datapath
  //======================================
  Datapath datapath (
    .clk(clk),
    .rst(rst),

    .Instruction(Instruction),
    .ReadData(mem_rdata),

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

  assign instr_addr = PC;

  //======================================
  // Control Unit
  //======================================
  ControlUnit control_unit (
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
    .Branch(),
    .Jump(),
    .JALRSrc(JALRSrc),
    .PCSrc(PCSrc)
  );

  //======================================
  // Expose các tín hiệu Data Memory ra ngoài
  //======================================
  assign mem_we    = MemWrite;
  assign mem_re    = MemRead;
  assign mem_addr  = ALUResult;
  assign mem_wdata = WriteData;

`ifndef ASIC_BUILD
  //======================================
  // Debug signals
  //======================================
  assign debug_pc         = PC;
  assign debug_reg_write  = RegWrite;
  assign debug_alu_result = ALUResult;

  // rd_addr / rd_data nếu Datapath không xuất ra
  assign debug_rd_addr    = 5'd0;
  assign debug_rd_data    = 32'd0;
`endif

endmodule
