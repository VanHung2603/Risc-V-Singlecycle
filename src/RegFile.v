// RegFile.v - Register File for PicoRV32
// 32 thanh ghi 32-bit (x0-x31), x0 luôn = 0
// Đọc tổ hợp (combinational), ghi đồng bộ (synchronous)

module RegFile (
    input  wire        clk,         // Clock hệ thống
    input  wire        rst,         // Reset đồng bộ
    input  wire        RegWrite,    // Tín hiệu cho phép ghi
    input  wire [4:0]  rs1_addr,    // Địa chỉ thanh ghi nguồn 1
    input  wire [4:0]  rs2_addr,    // Địa chỉ thanh ghi nguồn 2
    input  wire [4:0]  rd_addr,     // Địa chỉ thanh ghi đích
    input  wire [31:0] rd_data,     // Dữ liệu ghi vào rd
    output wire [31:0] rs1_data,    // Dữ liệu đọc từ rs1
    output wire [31:0] rs2_data     // Dữ liệu đọc từ rs2
);

    // Khai báo 32 thanh ghi 32-bit
    // x0 sẽ được xử lý đặc biệt (luôn = 0)
    reg [31:0] registers [31:0];

    // Đọc dữ liệu (combinational logic)
    // x0 luôn trả về 0, các thanh ghi khác trả về giá trị lưu trữ
    assign rs1_data = (rs1_addr == 5'b0) ? 32'b0 : registers[rs1_addr];
    assign rs2_data = (rs2_addr == 5'b0) ? 32'b0 : registers[rs2_addr];

    // Ghi dữ liệu (synchronous logic)
    integer i;
    always @(posedge clk) begin
        if (rst) begin
            // Reset tất cả thanh ghi về 0
            for (i = 0; i < 32; i = i + 1) begin
                registers[i] <= 32'b0;
            end
        end else if (RegWrite) begin
            // Chỉ ghi nếu RegWrite = 1 và rd_addr != 0 (bảo vệ x0)
            if (rd_addr != 5'b0) begin
                registers[rd_addr] <= rd_data;
            end
            // Nếu rd_addr = 0, không làm gì (x0 luôn = 0)
        end
    end

    // Khối initial cho simulation (không tổng hợp)
    // Đảm bảo tất cả thanh ghi = 0 khi bắt đầu simulation
    initial begin
        for (i = 0; i < 32; i = i + 1) begin
            registers[i] = 32'b0;
        end
    end

endmodule