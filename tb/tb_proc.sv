// =============================================================================
// Testbench: tb_proc
// Mo ta    : Mo phong kiem tra doc lap module proc (Phan 1 - Lab 5)
//            Kiem tra day du 7 lenh: mvi, mv, add, sub, st, ld, mvnz.
// =============================================================================
`timescale 1ns/1ps

module tb_proc;

    logic       clk;
    logic       resetn;
    logic       run;
    logic [8:0] din;
    logic [8:0] addr;
    logic [8:0] dout;
    logic       w;
    logic       done;
    logic [8:0] bus_wires;
    logic [2:0] tstep_out;

    // Mo hinh RAM dong bo nho ngay trong testbench de cung cap lenh cho proc
    logic [8:0] fake_ram [0:127];
    logic [6:0] ram_addr_reg;

    // DUT: Enhanced Processor
    proc dut (
        .clk       (clk),
        .resetn    (resetn),
        .run       (run),
        .din       (din),
        .addr      (addr),
        .dout      (dout),
        .w         (w),
        .done      (done),
        .bus_wires (bus_wires),
        .tstep_out (tstep_out)
    );

    // Dong bo RAM gia lap (registered input, unregistered output)
    always_ff @(posedge clk) begin
        if (w && (addr[8:7] == 2'b00)) begin
            fake_ram[addr[6:0]] <= dout;
        end
        ram_addr_reg <= addr[6:0];
    end
    assign din = fake_ram[ram_addr_reg];

    // Tao xung clock 50 MHz (chu ky 20 ns)
    initial clk = 1'b0;
    always #10 clk = ~clk;

    initial begin
        // Khoi tao RAM
        for (int i = 0; i < 128; i++) fake_ram[i] = 9'd0;
        ram_addr_reg = 7'd0;

        // Chuong trinh test ca 7 lenh:
        // 00: mvi R0, #5          -> R0 = 5
        // 02: mv  R1, R0          -> R1 = 5
        // 03: add R0, R1          -> R0 = 10 (G = 10)
        // 04: mvi R2, #0x20       -> R2 = 0x20 (dia chi RAM)
        // 06: st  R0, [R2]        -> RAM[0x20] = 10
        // 07: ld  R3, [R2]        -> R3 = 10
        // 08: sub R3, R1          -> R3 = 5 (G = 5 != 0)
        // 09: mvnz R4, R3         -> R4 = 5 (thuc thi vi G != 0)
        // 0A: sub R3, R1          -> R3 = 0 (G = 0)
        // 0B: mvnz R5, R0         -> R5 van = 0 (KHONG thuc thi vi G == 0)
        fake_ram[8'h00] = 9'b001_000_000; // mvi R0, #5
        fake_ram[8'h01] = 9'd5;
        fake_ram[8'h02] = 9'b000_001_000; // mv  R1, R0
        fake_ram[8'h03] = 9'b010_000_001; // add R0, R1
        fake_ram[8'h04] = 9'b001_010_000; // mvi R2, #0x20
        fake_ram[8'h05] = 9'h020;
        fake_ram[8'h06] = 9'b101_000_010; // st  R0, [R2]
        fake_ram[8'h07] = 9'b100_011_010; // ld  R3, [R2]
        fake_ram[8'h08] = 9'b011_011_001; // sub R3, R1
        fake_ram[8'h09] = 9'b110_100_011; // mvnz R4, R3
        fake_ram[8'h0A] = 9'b011_011_001; // sub R3, R1
        fake_ram[8'h0B] = 9'b110_101_000; // mvnz R5, R0

        // Reset he thong
        resetn = 1'b0;
        run    = 1'b0;
        #25;
        resetn = 1'b1;
        #20;
        run    = 1'b1;

        // Cho chay xong 10 lenh (~70 chu ky clock)
        repeat (70) @(posedge clk);

        run = 1'b0;
        repeat (5) @(posedge clk);

        // Kiem tra ket qua
        $display("=== KET QUA TESTBENCH tb_proc ===");
        $display("R0 = %0d (ky vong 10)", dut.u_datapath.r0_q);
        $display("R1 = %0d (ky vong 5)",  dut.u_datapath.r1_q);
        $display("R2 = %0d (ky vong 32)", dut.u_datapath.r2_q);
        $display("R3 = %0d (ky vong 0)",  dut.u_datapath.r3_q);
        $display("R4 = %0d (ky vong 5)",  dut.u_datapath.r4_q);
        $display("R5 = %0d (ky vong 0)",  dut.u_datapath.r5_q);
        $display("RAM[0x20] = %0d (ky vong 10)", fake_ram[8'h20]);

        if (dut.u_datapath.r0_q == 9'd10 &&
            dut.u_datapath.r1_q == 9'd5  &&
            dut.u_datapath.r3_q == 9'd0  &&
            dut.u_datapath.r4_q == 9'd5  &&
            dut.u_datapath.r5_q == 9'd0  &&
            fake_ram[8'h20]     == 9'd10) begin
            $display(">>> PASS: Tat ca 7 lenh hoat dong chinh xac! <<<");
        end else begin
            $display(">>> FAIL: Co sai lech trong ket qua! <<<");
        end

        $finish;
    end

endmodule
