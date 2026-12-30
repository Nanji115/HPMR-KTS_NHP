// =============================================================================
// Module: top_system
// Mo ta : He thong hoan chinh theo Hinh 2 - Lab 5.
//         Ket noi:
//           - Synchronizer cho tin hieu bat dong bo Run (SW9)
//           - Enhanced Processor (proc)
//           - Mach giai ma dia chi (addr_decoder)
//           - Bo nho RAM 1-Port 128x9 (ram_1port)
//           - Thanh ghi ngo ra LEDs 9-bit (led_reg -> LEDR[8:0])
// =============================================================================
module top_system #(
    parameter string INIT_MIF = "inst_mem.mif",
    parameter string INIT_MEM = "inst_mem.mem"
) (
    input  logic       clk,      // Clock 50 MHz (CLOCK_50)
    input  logic       resetn,   // Active-low Reset (KEY0)
    input  logic       run,      // Tin hieu chay (SW9 - se duoc dong bo 2-FF)
    output logic [8:0] leds,     // Ngo ra hien thi LED (LEDR[8:0])
    output logic       done      // Tin hieu Done cua CPU (tuy chon quan sat)
);

    // Tin hieu noi bo
    logic       run_sync;
    logic [8:0] addr;
    logic [8:0] dout;
    logic [8:0] din;
    logic       w;

    logic       ram_wr_en;
    logic       led_en;
    logic [6:0] ram_addr;

    // 1. Dong bo tin hieu bat dong bo Run (SW9) ve mien clock 50 MHz
    synchronizer u_run_sync (
        .clk      (clk),
        .resetn   (resetn),
        .async_in (run),
        .sync_out (run_sync)
    );

    // 2. Bo xu ly nang cao (Enhanced Processor)
    proc u_proc (
        .clk       (clk),
        .resetn    (resetn),
        .run       (run_sync),
        .din       (din),
        .addr      (addr),
        .dout      (dout),
        .w         (w),
        .done      (done),
        .bus_wires (),
        .tstep_out ()
    );

    // 3. Mach giai ma dia chi (A8A7=00 -> RAM, A8A7=01 -> LEDs)
    addr_decoder u_addr_decoder (
        .addr      (addr),
        .w         (w),
        .ram_wr_en (ram_wr_en),
        .led_en    (led_en),
        .ram_addr  (ram_addr)
    );

    // 4. Bo nho RAM 128 x 9-bit (co the thay bang Quartus IP RAM: 1-PORT)
    ram_1port #(
        .DATA_WIDTH (9),
        .ADDR_WIDTH (7),
        .DEPTH      (128),
        .INIT_MIF   (INIT_MIF),
        .INIT_MEM   (INIT_MEM)
    ) u_ram (
        .clk   (clk),
        .addr  (ram_addr),
        .data  (dout),
        .wr_en (ram_wr_en),
        .q     (din)
    );

    // 5. Thanh ghi ngo ra LED 9-bit
    led_reg #(.WIDTH(9)) u_led_reg (
        .clk    (clk),
        .resetn (resetn),
        .en     (led_en),
        .d      (dout),
        .leds   (leds)
    );

endmodule
