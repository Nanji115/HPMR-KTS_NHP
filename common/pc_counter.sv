// =============================================================================
// Module: pc_counter
// Mo ta : Bo dem chuong trinh R7 (Program Counter - PC) 9-bit cho Lab 5.
//         - Khi resetn = 0 : PC reset ve dia chi 0.
//         - Khi load = 1   : Nap song song gia tri moi tu Bus (nhay / mv / mvi R7).
//         - Khi incr = 1   : Tang PC len 1 (incr_pc).
// =============================================================================
module pc_counter #(
    parameter int WIDTH = 9
) (
    input  logic             clk,
    input  logic             resetn,
    input  logic             load,   // R7_in (L)
    input  logic             incr,   // incr_pc (E)
    input  logic [WIDTH-1:0] d,      // Du lieu tu Bus
    output logic [WIDTH-1:0] q       // Gia tri PC hien tai (R7)
);

    always_ff @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            q <= '0;
        end else if (load) begin
            q <= d;
        end else if (incr) begin
            q <= q + 1'b1;
        end
    end

endmodule
