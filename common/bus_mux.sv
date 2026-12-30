// =============================================================================
// Module: bus_mux
// Mo ta : Bo don kenh (Multiplexer 10-sang-1) 9-bit dua du lieu len Bus chinh.
//         Chon 1 trong 10 nguon: R0..R7, G, hoac DIN theo tin hieu one-hot.
// =============================================================================
module bus_mux #(
    parameter int WIDTH = 9
) (
    input  logic [WIDTH-1:0] r0,
    input  logic [WIDTH-1:0] r1,
    input  logic [WIDTH-1:0] r2,
    input  logic [WIDTH-1:0] r3,
    input  logic [WIDTH-1:0] r4,
    input  logic [WIDTH-1:0] r5,
    input  logic [WIDTH-1:0] r6,
    input  logic [WIDTH-1:0] r7,
    input  logic [WIDTH-1:0] g,
    input  logic [WIDTH-1:0] din,

    input  logic [7:0]       r_out,   // r_out[0]..r_out[7] chon R0..R7
    input  logic             g_out,   // chon G
    input  logic             din_out, // chon DIN

    output logic [WIDTH-1:0] bus_wires
);

    logic [9:0] sel;
    assign sel = {r_out, g_out, din_out};

    always_comb begin
        case (sel)
            10'b0000_0001_00: bus_wires = r0;
            10'b0000_0010_00: bus_wires = r1;
            10'b0000_0100_00: bus_wires = r2;
            10'b0000_1000_00: bus_wires = r3;
            10'b0001_0000_00: bus_wires = r4;
            10'b0010_0000_00: bus_wires = r5;
            10'b0100_0000_00: bus_wires = r6;
            10'b1000_0000_00: bus_wires = r7;
            10'b0000_0000_10: bus_wires = g;
            10'b0000_0000_01: bus_wires = din;
            default:          bus_wires = '0;
        endcase
    end

endmodule
