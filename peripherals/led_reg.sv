// =============================================================================
// Module: led_reg
// Mo ta : Thanh ghi ngo ra 9-bit dieu khien LEDR[8:0] (Hinh 2 - Lab 5).
//         Luu gia tri tu DOUT khi tin hieu enable (led_en) o muc cao.
// =============================================================================
module led_reg #(
    parameter int WIDTH = 9
) (
    input  logic             clk,
    input  logic             resetn,
    input  logic             en,
    input  logic [WIDTH-1:0] d,
    output logic [WIDTH-1:0] leds
);

    regn #(.WIDTH(WIDTH)) u_led_reg (
        .clk    (clk),
        .resetn (resetn),
        .en     (en),
        .d      (d),
        .q      (leds)
    );

endmodule
