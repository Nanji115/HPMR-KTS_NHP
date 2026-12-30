// =============================================================================
// Module: de_board_top
// Mo ta : Wrapper dinh danh chan chuan cho kit FPGA Intel DE-series
//         (DE10-Lite / DE1-SoC / DE2-115) theo huong dan trang 4-5 Lab 5:
//           - CLOCK_50 -> Clock 50 MHz
//           - KEY[0]   -> Resetn (nhan nut KEY0 la muc 0 -> reset)
//           - SW[9]    -> Run
//           - LEDR[8:0]-> LEDs output register
//           - LEDR[9]  -> Hien thi trang thai Done (tuy chon)
// =============================================================================
module de_board_top (
    input  logic       CLOCK_50,
    input  logic [0:0] KEY,
    input  logic [9:9] SW,
    output logic [9:0] LEDR
);

    top_system #(
        .INIT_MIF ("inst_mem.mif"),
        .INIT_MEM ("inst_mem.mem")
    ) u_system (
        .clk    (CLOCK_50),
        .resetn (KEY[0]),
        .run    (SW[9]),
        .leds   (LEDR[8:0]),
        .done   (LEDR[9])
    );

endmodule
