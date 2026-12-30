// =============================================================================
// Module: alu_addsub
// Mo ta : Khoi cong/tru 9-bit (AddSub) cho bo xu ly.
//         - add_sub = 0: result = a + b
//         - add_sub = 1: result = a - b
// =============================================================================
module alu_addsub #(
    parameter int WIDTH = 9
) (
    input  logic [WIDTH-1:0] a,
    input  logic [WIDTH-1:0] b,
    input  logic             add_sub, // 0: Cong (ADD), 1: Tru (SUB)
    output logic [WIDTH-1:0] result
);

    always_comb begin
        if (add_sub) begin
            result = a - b;
        end else begin
            result = a + b;
        end
    end

endmodule
