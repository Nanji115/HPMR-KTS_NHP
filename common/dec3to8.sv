// =============================================================================
// Module: dec3to8
// Mo ta : Bo giai ma 3-sang-8 dung de chon thanh ghi Rx hoac Ry (R0..R7).
//         Quy uoc bit: y[0] tuong ung R0, y[1] tuong ung R1, ..., y[7] tuong ung R7.
// =============================================================================
module dec3to8 (
    input  logic [2:0] w,
    input  logic       en,
    output logic [7:0] y
);

    always_comb begin
        if (en) begin
            case (w)
                3'b000:  y = 8'b0000_0001; // R0
                3'b001:  y = 8'b0000_0010; // R1
                3'b010:  y = 8'b0000_0100; // R2
                3'b011:  y = 8'b0000_1000; // R3
                3'b100:  y = 8'b0001_0000; // R4
                3'b101:  y = 8'b0010_0000; // R5
                3'b110:  y = 8'b0100_0000; // R6
                3'b111:  y = 8'b1000_0000; // R7 (PC)
                default: y = 8'b0000_0000;
            endcase
        end else begin
            y = 8'b0000_0000;
        end
    end

endmodule
