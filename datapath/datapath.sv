// =============================================================================
// Module: datapath
// Mo ta : Khoi duong du lieu (Datapath) va he thong Bus 9-bit cua Enhanced
//         Processor (Hinh 1 - Lab 5).
//         Ket noi cac thanh ghi R0..R6, PC (R7), A, G, ALU (AddSub), IR,
//         ADDR, DOUT, Flip-Flop W va bo don kenh Bus.
// =============================================================================
module datapath (
    input  logic       clk,
    input  logic       resetn,
    input  logic [8:0] din,         // Du lieu / lenh doc tu RAM vao

    // Cac tin hieu dieu khien tu Control Unit
    input  logic [7:0] r_in,
    input  logic [7:0] r_out,
    input  logic       a_in,
    input  logic       g_in,
    input  logic       g_out,
    input  logic       din_out,
    input  logic       add_sub,
    input  logic       ir_in,
    input  logic       incr_pc,
    input  logic       addr_in,
    input  logic       dout_in,
    input  logic       w_d,

    // Cac tin hieu phan hoi ve Control Unit
    output logic [8:0] ir,
    output logic       g_not_zero,

    // Cac ngo ra giao tiep bo nho / ngoai vi va quan sat debug
    output logic [8:0] addr,
    output logic [8:0] dout,
    output logic       w,
    output logic [8:0] bus_wires
);

    // Day noi ngo ra cua cac thanh ghi noi bo
    logic [8:0] r0_q, r1_q, r2_q, r3_q, r4_q, r5_q, r6_q, r7_q;
    logic [8:0] a_q, g_q;
    logic [8:0] alu_res;

    // -------------------------------------------------------------------------
    // 1. Cac thanh ghi da dung R0..R6 (9-bit)
    // -------------------------------------------------------------------------
    regn #(.WIDTH(9)) u_reg_r0 (.clk(clk), .resetn(resetn), .en(r_in[0]), .d(bus_wires), .q(r0_q));
    regn #(.WIDTH(9)) u_reg_r1 (.clk(clk), .resetn(resetn), .en(r_in[1]), .d(bus_wires), .q(r1_q));
    regn #(.WIDTH(9)) u_reg_r2 (.clk(clk), .resetn(resetn), .en(r_in[2]), .d(bus_wires), .q(r2_q));
    regn #(.WIDTH(9)) u_reg_r3 (.clk(clk), .resetn(resetn), .en(r_in[3]), .d(bus_wires), .q(r3_q));
    regn #(.WIDTH(9)) u_reg_r4 (.clk(clk), .resetn(resetn), .en(r_in[4]), .d(bus_wires), .q(r4_q));
    regn #(.WIDTH(9)) u_reg_r5 (.clk(clk), .resetn(resetn), .en(r_in[5]), .d(bus_wires), .q(r5_q));
    regn #(.WIDTH(9)) u_reg_r6 (.clk(clk), .resetn(resetn), .en(r_in[6]), .d(bus_wires), .q(r6_q));

    // -------------------------------------------------------------------------
    // 2. Thanh ghi R7 kiem Program Counter (bo dem co nap song song)
    // -------------------------------------------------------------------------
    pc_counter #(.WIDTH(9)) u_reg_r7_pc (
        .clk    (clk),
        .resetn (resetn),
        .load   (r_in[7]),
        .incr   (incr_pc),
        .d      (bus_wires),
        .q      (r7_q)
    );

    // -------------------------------------------------------------------------
    // 3. Thanh ghi A, khoi ALU (AddSub) va thanh ghi ket qua G
    // -------------------------------------------------------------------------
    regn #(.WIDTH(9)) u_reg_a (
        .clk    (clk),
        .resetn (resetn),
        .en     (a_in),
        .d      (bus_wires),
        .q      (a_q)
    );

    alu_addsub #(.WIDTH(9)) u_alu (
        .a       (a_q),
        .b       (bus_wires),
        .add_sub (add_sub),
        .result  (alu_res)
    );

    regn #(.WIDTH(9)) u_reg_g (
        .clk    (clk),
        .resetn (resetn),
        .en     (g_in),
        .d      (alu_res),
        .q      (g_q)
    );

    // Co bao G != 0 phuc vu cho lenh mvnz
    assign g_not_zero = (g_q != 9'd0);

    // -------------------------------------------------------------------------
    // 4. Thanh ghi lenh IR (nap truc tiep tu ngo vao DIN)
    // -------------------------------------------------------------------------
    regn #(.WIDTH(9)) u_reg_ir (
        .clk    (clk),
        .resetn (resetn),
        .en     (ir_in),
        .d      (din),
        .q      (ir)
    );

    // -------------------------------------------------------------------------
    // 5. Cac thanh ghi giao tiep bo nho / ngoai vi: ADDR, DOUT va Flip-Flop W
    // -------------------------------------------------------------------------
    regn #(.WIDTH(9)) u_reg_addr (
        .clk    (clk),
        .resetn (resetn),
        .en     (addr_in),
        .d      (bus_wires),
        .q      (addr)
    );

    regn #(.WIDTH(9)) u_reg_dout (
        .clk    (clk),
        .resetn (resetn),
        .en     (dout_in),
        .d      (bus_wires),
        .q      (dout)
    );

    // Flip-Flop 1-bit tao tin hieu ghi W dong bo voi ADDR va DOUT
    regn #(.WIDTH(1)) u_ff_w (
        .clk    (clk),
        .resetn (resetn),
        .en     (1'b1),
        .d      (w_d),
        .q      (w)
    );

    // -------------------------------------------------------------------------
    // 6. Bo don kenh Bus chinh (Multiplexer 10-sang-1)
    // -------------------------------------------------------------------------
    bus_mux #(.WIDTH(9)) u_bus_mux (
        .r0        (r0_q),
        .r1        (r1_q),
        .r2        (r2_q),
        .r3        (r3_q),
        .r4        (r4_q),
        .r5        (r5_q),
        .r6        (r6_q),
        .r7        (r7_q),
        .g         (g_q),
        .din       (din),
        .r_out     (r_out),
        .g_out     (g_out),
        .din_out   (din_out),
        .bus_wires (bus_wires)
    );

endmodule
