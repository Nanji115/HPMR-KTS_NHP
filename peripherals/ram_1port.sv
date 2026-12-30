module ram_1port #(
    parameter int DATA_WIDTH = 9,
    parameter int ADDR_WIDTH = 7,                 // 2^7 = 128 words
    parameter int DEPTH      = 128,
    parameter     INIT_MIF   = "inst_mem.mif",    // Dùng cho Quartus Synthesis
    parameter     INIT_MEM   = "inst_mem.mem"     // Dùng cho Simulation ($readmemb)
) (
    input  logic                  clk,
    input  logic [ADDR_WIDTH-1:0] addr,
    input  logic [DATA_WIDTH-1:0] data,
    input  logic                  wr_en,
    output logic [DATA_WIDTH-1:0] q
);

    (* ram_init_file = INIT_MIF *)
    logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    logic [ADDR_WIDTH-1:0] addr_reg = '0;

    // synthesis translate_off
    initial begin
        for (int i = 0; i < DEPTH; i++) begin
            mem[i] = '0;
        end
        $readmemb(INIT_MEM, mem);
    end
    // synthesis translate_on

    always_ff @(posedge clk) begin
        if (wr_en) begin
            mem[addr] <= data;
        end
        addr_reg <= addr;
    end

    assign q = mem[addr_reg];

endmodule