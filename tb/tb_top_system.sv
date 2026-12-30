// =============================================================================
// Testbench: tb_top_system
// Mo ta    : Mo phong he thong hoan chinh (Phan 2 - Lab 5: CPU + RAM + LEDs).
//            Su dung inst_mem_sim.mem (vong tre ngan = 2) de thay LEDs tang
//            nhanh chong va kiem tra luon ca doc/ghi RAM.
// =============================================================================
`timescale 1ns/1ps

module tb_top_system;

    logic       clk;
    logic       resetn;
    logic       run;
    logic [8:0] leds;
    logic       done;

    // DUT: Full Lab 5 System
    // Luu y: Chinh duong dan INIT_MEM tuy theo thu muc chay Questa/ModelSim cua ban
    top_system #(
        .INIT_MIF ("memory/inst_mem_sim.mif"),
        .INIT_MEM ("memory/inst_mem_sim.mem")
    ) dut (
        .clk    (clk),
        .resetn (resetn),
        .run    (run),
        .leds   (leds),
        .done   (done)
    );

    // Xung clock 50 MHz (chu ky 20 ns)
    initial clk = 1'b0;
    always #10 clk = ~clk;

    // Theo doi moi lan gia tri LEDs thay doi
    always @(leds) begin
        $display("[t=%0t ns] LEDs thay doi -> %0d (9'b%09b)", $time, leds, leds);
    end

    initial begin
        resetn = 1'b0;
        run    = 1'b0;
        #35;
        resetn = 1'b1;
        #20;
        run    = 1'b1;

        // Chay 1000 chu ky clock (~20 us) de xem LEDs dem tu 0 len 7
        repeat (1000) @(posedge clk);

        $display("=== KET THUC MO PHONG tb_top_system ===");
        $display("Gia tri LEDs cuoi cung    = %0d", leds);
        $display("Gia tri RAM[0x40] hien tai = %0d", dut.u_ram.mem[7'h40]);
        $finish;
    end

endmodule
