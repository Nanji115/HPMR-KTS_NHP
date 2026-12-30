// =============================================================================
// Module: regn
// Mo ta : Thanh ghi N-bit (mac dinh 9-bit) co tin hieu cho phep nap (en)
//         va reset bat dong bo tich cuc muc thap (resetn).
// =============================================================================
module regn #(
    parameter int WIDTH = 9
) (
    input  logic             clk,
    input  logic             resetn,
    input  logic             en,
    input  logic [WIDTH-1:0] d,
    output logic [WIDTH-1:0] q
);

    always_ff @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            q <= '0;
        end else if (en) begin
            q <= d;
        end
    end

endmodule
