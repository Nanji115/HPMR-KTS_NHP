// =============================================================================
// Module: proc
// Mo ta : Module cap tren cua Enhanced Processor (Hinh 1 - Lab 5).
//         Ket noi Control Unit va Datapath.
//         Co the dung truc tiep cho Phan 1 cua Lab 5 (mo phong doc lap CPU).
// =============================================================================
module proc (
    input  logic       clk,
    input  logic       resetn,
    input  logic       run,
    input  logic [8:0] din,

    output logic [8:0] addr,
    output logic [8:0] dout,
    output logic       w,
    output logic       done,
    output logic [8:0] bus_wires,   // Ngo ra phu de quan sat Bus tren waveform
    output logic [2:0] tstep_out    // Ngo ra phu de quan sat trang thai FSM
);

    // Day noi tin hieu dieu khien giua Control Unit va Datapath
    logic [8:0] ir;
    logic       g_not_zero;
    logic [7:0] r_in;
    logic [7:0] r_out;
    logic       a_in;
    logic       g_in;
    logic       g_out;
    logic       din_out;
    logic       add_sub;
    logic       ir_in;
    logic       incr_pc;
    logic       addr_in;
    logic       dout_in;
    logic       w_d;

    // Khoi dieu khien FSM
    control_unit u_control_unit (
        .clk        (clk),
        .resetn     (resetn),
        .run        (run),
        .ir         (ir),
        .g_not_zero (g_not_zero),
        .r_in       (r_in),
        .r_out      (r_out),
        .a_in       (a_in),
        .g_in       (g_in),
        .g_out      (g_out),
        .din_out    (din_out),
        .add_sub    (add_sub),
        .ir_in      (ir_in),
        .incr_pc    (incr_pc),
        .addr_in    (addr_in),
        .dout_in    (dout_in),
        .w_d        (w_d),
        .done       (done),
        .tstep_out  (tstep_out)
    );

    // Khoi duong du lieu & Bus
    datapath u_datapath (
        .clk        (clk),
        .resetn     (resetn),
        .din        (din),
        .r_in       (r_in),
        .r_out      (r_out),
        .a_in       (a_in),
        .g_in       (g_in),
        .g_out      (g_out),
        .din_out    (din_out),
        .add_sub    (add_sub),
        .ir_in      (ir_in),
        .incr_pc    (incr_pc),
        .addr_in    (addr_in),
        .dout_in    (dout_in),
        .w_d        (w_d),
        .ir         (ir),
        .g_not_zero (g_not_zero),
        .addr       (addr),
        .dout       (dout),
        .w          (w),
        .bus_wires  (bus_wires)
    );

endmodule
