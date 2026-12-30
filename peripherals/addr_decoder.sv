// =============================================================================
// Module: addr_decoder
// Mo ta : Mach giai ma dia chi theo Hinh 2 - Lab 5.
//         - Khi A8A7 = 00 va W = 1 -> Cho phep ghi vao RAM (ram_wr_en = 1).
//         - Khi A8A7 = 01 va W = 1 -> Cho phep ghi vao thanh ghi LEDs (led_en = 1).
//         - 7 bit thap A6..A0 noi thang toi cong dia chi RAM 128 tu (2^7 = 128).
// =============================================================================
module addr_decoder (
    input  logic [8:0] addr,
    input  logic       w,
    output logic       ram_wr_en,
    output logic       led_en,
    output logic [6:0] ram_addr
);

    logic sel_ram;
    logic sel_led;

    // Giong het 2 cong NOR va 2 cong AND trong Hinh 2 cua Lab 5
    assign sel_ram   = ~(addr[8] | addr[7]);     // A8A7 == 2'b00
    assign sel_led   = ~(addr[8] | (~addr[7]));  // A8A7 == 2'b01

    assign ram_wr_en = sel_ram & w;
    assign led_en    = sel_led & w;
    assign ram_addr  = addr[6:0];

endmodule
