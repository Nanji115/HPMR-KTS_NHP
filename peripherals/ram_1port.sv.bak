// =============================================================================
// Module: ram_1port
// Mo ta : Bo nho RAM dong bo 1 cong (Synchronous 1-Port SRAM) 128 x 9-bit
//         theo dung yeu cau Lab 5:
//         - Ngo vao dia chi (addr), du lieu (data) va ghi (wr_en) la DONG BO (registered).
//         - Ngo ra du lieu (q) la KHONG DONG BO (unregistered output).
//
// Luu y su dung:
//   1. Khi tong hop bang Quartus Prime:
//      Thuoc tinh (* ram_init_file = INIT_MIF *) se tu dong nap file .mif vao Block RAM.
//      (Ban cung co the thay module nay bang IP "RAM: 1-PORT" tao tu Quartus IP Catalog
//      voi thong so: 9-bit wide, 128 words deep, unregistered output, init = inst_mem.mif).
//   2. Khi mo phong bang Questa/ModelSim:
//      Khoi `ifndef SYNTHESIS su dung $readmemb de nap file .mem tuong ung.
// =============================================================================
module ram_1port #(
    parameter int    DATA_WIDTH = 9,
    parameter int    ADDR_WIDTH = 7,                 // 2^7 = 128 words
    parameter int    DEPTH      = 128,
    parameter string INIT_MIF   = "inst_mem.mif",    // Dung cho Quartus Synthesis
    parameter string INIT_MEM   = "inst_mem.mem"     // Dung cho Simulation ($readmemb)
) (
    input  logic                  clk,
    input  logic [ADDR_WIDTH-1:0] addr,
    input  logic [DATA_WIDTH-1:0] data,
    input  logic                  wr_en,
    output logic [DATA_WIDTH-1:0] q
);

    // Mang nho RAM co thuoc tinh khoi tao file .mif cho Quartus
    (* ram_init_file = INIT_MIF *)
    logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    // Thanh ghi chot dia chi ngo vao (registered input address)
    logic [ADDR_WIDTH-1:0] addr_reg = '0;

    // Khoi tao RAM khi mo phong (bo qua khi tong hop FPGA)
    `ifndef SYNTHESIS
    initial begin
        for (int i = 0; i < DEPTH; i++) begin
            mem[i] = '0;
        end
        $readmemb(INIT_MEM, mem);
    end
    `endif

    // Ghi dong bo & chot dia chi tai canh len clock
    always_ff @(posedge clk) begin
        if (wr_en) begin
            mem[addr] <= data;
        end
        addr_reg <= addr;
    end

    // Ngo ra KHONG dang ky (unregistered output - doc to hop tu addr_reg)
    assign q = mem[addr_reg];

endmodule
