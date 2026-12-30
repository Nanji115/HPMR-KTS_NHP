// =============================================================================
// Module: synchronizer
// Mo ta : Mach dong bo 2 tang Flip-Flop (2-FF Synchronizer) cho tin hieu
//         bat dong bo tu ben ngoai (vi du: cong tac SW9 dieu khien Run)
//         nham tranh loi metastability khi chay o 50 MHz (yeu cau Lab 5).
// =============================================================================
module synchronizer (
    input  logic clk,
    input  logic resetn,
    input  logic async_in,
    output logic sync_out
);

    logic stage1;

    always_ff @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            stage1   <= 1'b0;
            sync_out <= 1'b0;
        end else begin
            stage1   <= async_in;
            sync_out <= stage1;
        end
    end

endmodule
