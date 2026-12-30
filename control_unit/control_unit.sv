// =============================================================================
// Module: control_unit
// Mo ta : Khoi dieu khien FSM cho Enhanced Processor (Lab 5).
//
// Khuon dang lenh 9-bit trong IR: [8:6] = III (opcode), [5:3] = XXX (Rx), [2:0] = YYY (Ry)
// Tap lenh ho tro (7 lenh):
//   000 (0): mv   Rx, Ry    -> Rx <- Ry
//   001 (1): mvi  Rx, #D    -> Rx <- D (tu lenh ke tiep trong RAM)
//   010 (2): add  Rx, Ry    -> Rx <- Rx + Ry
//   011 (3): sub  Rx, Ry    -> Rx <- Rx - Ry
//   100 (4): ld   Rx, [Ry]  -> Rx <- RAM[Ry]
//   101 (5): st   Rx, [Ry]  -> RAM/LED[Ry] <- Rx
//   110 (6): mvnz Rx, Ry    -> Neu G != 0 thi Rx <- Ry
//
// Chu trinh FSM 6 trang thai (T0..T5) tinh den do tre 1 chu ky cua RAM dong bo:
//   T0: Neu Run=1 -> Dua PC(R7) vao ADDR, tang PC (incr_pc=1) -> sang T1.
//   T1: Cho 1 chu ky de thanh ghi dia chi ben trong RAM chot ADDR -> sang T2.
//   T2: Du lieu lenh da co tren DIN -> chot vao IR (ir_in=1) -> sang T3.
//   T3..T5: Thuc thi lenh tuy theo opcode (xem chi tiet ben duoi).
// =============================================================================
module control_unit (
    input  logic       clk,
    input  logic       resetn,
    input  logic       run,
    input  logic [8:0] ir,          // Lenh hien tai tu thanh ghi IR
    input  logic       g_not_zero,  // 1 neu thanh ghi G != 0 (dung cho mvnz)

    // Tin hieu dieu khien Datapath
    output logic [7:0] r_in,        // Cho phep nap R0..R7 (r_in[7] la load song song cho PC)
    output logic [7:0] r_out,       // Dua R0..R7 len Bus
    output logic       a_in,        // Nap thanh ghi A
    output logic       g_in,        // Nap thanh ghi G
    output logic       g_out,       // Dua G len Bus
    output logic       din_out,     // Dua DIN len Bus
    output logic       add_sub,     // 0: ADD, 1: SUB
    output logic       ir_in,       // Nap thanh ghi IR tu DIN
    output logic       incr_pc,     // Tang PC (R7) them 1
    output logic       addr_in,     // Nap thanh ghi ADDR tu Bus
    output logic       dout_in,     // Nap thanh ghi DOUT tu Bus
    output logic       w_d,         // Ngo vao D cho Flip-Flop W (Write enable)
    output logic       done,        // Bao hieu hoan thanh 1 lenh
    output logic [2:0] tstep_out    // Xuat trang thai FSM de quan sat waveform
);

    // Ma lenh (Opcode) 3-bit
    localparam logic [2:0] OP_MV   = 3'b000;
    localparam logic [2:0] OP_MVI  = 3'b001;
    localparam logic [2:0] OP_ADD  = 3'b010;
    localparam logic [2:0] OP_SUB  = 3'b011;
    localparam logic [2:0] OP_LD   = 3'b100;
    localparam logic [2:0] OP_ST   = 3'b101;
    localparam logic [2:0] OP_MVNZ = 3'b110;

    // Trang thai FSM
    typedef enum logic [2:0] {
        T0 = 3'd0, // Fetch 1: ADDR <- PC, PC <- PC + 1
        T1 = 3'd1, // Fetch 2: Cho RAM chot dia chi (registered input)
        T2 = 3'd2, // Fetch 3: IR <- DIN
        T3 = 3'd3, // Execute 1
        T4 = 3'd4, // Execute 2
        T5 = 3'd5  // Execute 3
    } state_t;

    state_t state, next_state;

    // Tach cac truong trong thanh ghi lenh IR
    logic [2:0] opcode;
    logic [7:0] x_reg;
    logic [7:0] y_reg;

    assign opcode    = ir[8:6];
    assign tstep_out = state;

    // Giai ma dia chi thanh ghi Rx va Ry thanh one-hot 8-bit
    dec3to8 u_dec_x (
        .w  (ir[5:3]),
        .en (1'b1),
        .y  (x_reg)
    );

    dec3to8 u_dec_y (
        .w  (ir[2:0]),
        .en (1'b1),
        .y  (y_reg)
    );

    // -------------------------------------------------------------------------
    // 1. Thanh ghi trang thai FSM (Sequential)
    // -------------------------------------------------------------------------
    always_ff @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            state <= T0;
        end else begin
            state <= next_state;
        end
    end

    // -------------------------------------------------------------------------
    // 2. Logic chuyen trang thai ke tiep (Next-State Logic)
    // -------------------------------------------------------------------------
    always_comb begin
        next_state = T0;
        case (state)
            T0: next_state = run ? T1 : T0;
            T1: next_state = T2;
            T2: next_state = T3;

            T3: begin
                case (opcode)
                    OP_MV,
                    OP_MVNZ: next_state = T0; // Hoan thanh trong T3
                    OP_MVI,
                    OP_ADD,
                    OP_SUB,
                    OP_LD,
                    OP_ST:   next_state = T4; // Can them chu ky T4, T5
                    default: next_state = T0;
                endcase
            end

            T4: begin
                case (opcode)
                    OP_MVI,
                    OP_ADD,
                    OP_SUB,
                    OP_LD,
                    OP_ST:   next_state = T5;
                    default: next_state = T0;
                endcase
            end

            T5:      next_state = T0;
            default: next_state = T0;
        endcase
    end

    // -------------------------------------------------------------------------
    // 3. Logic tao tin hieu dieu khien (Output Logic)
    // -------------------------------------------------------------------------
    always_comb begin
        // Gia tri mac dinh = 0 de tranh phat sinh latch
        r_in    = 8'b0000_0000;
        r_out   = 8'b0000_0000;
        a_in    = 1'b0;
        g_in    = 1'b0;
        g_out   = 1'b0;
        din_out = 1'b0;
        add_sub = 1'b0;
        ir_in   = 1'b0;
        incr_pc = 1'b0;
        addr_in = 1'b0;
        dout_in = 1'b0;
        w_d     = 1'b0;
        done    = 1'b0;

        case (state)
            // --- FETCH CYCLE ---
            T0: begin
                // Chi bat dau nap lenh khi Run = 1
                if (run) begin
                    r_out[7] = 1'b1; // Dua PC (R7) len Bus
                    addr_in  = 1'b1; // Nap dia chi lenh vao ADDR
                    incr_pc  = 1'b1; // Tang PC tro toi o nho ke tiep
                end
            end

            T1: begin
                // Cho 1 chu ky de RAM dong bo chot ADDR vao thanh ghi dia chi ben trong
            end

            T2: begin
                // Du lieu tu RAM da xuat hien tren DIN -> nap vao IR
                ir_in = 1'b1;
            end

            // --- EXECUTE CYCLE ---
            T3: begin
                case (opcode)
                    OP_MV: begin
                        // mv Rx, Ry: Rx <- Ry
                        r_out = y_reg;
                        r_in  = x_reg;
                        done  = 1'b1;
                    end

                    OP_MVI: begin
                        // mvi Rx, #D: Buoc 1 - Dua PC (dia chi cua #D) vao ADDR va tang PC
                        r_out[7] = 1'b1;
                        addr_in  = 1'b1;
                        incr_pc  = 1'b1;
                    end

                    OP_ADD,
                    OP_SUB: begin
                        // add/sub Rx, Ry: Buoc 1 - Nap Rx vao thanh ghi A
                        r_out = x_reg;
                        a_in  = 1'b1;
                    end

                    OP_LD: begin
                        // ld Rx, [Ry]: Buoc 1 - Dua dia chi trong Ry vao ADDR
                        r_out   = y_reg;
                        addr_in = 1'b1;
                    end

                    OP_ST: begin
                        // st Rx, [Ry]: Buoc 1 - Dua dia chi trong Ry vao ADDR
                        r_out   = y_reg;
                        addr_in = 1'b1;
                    end

                    OP_MVNZ: begin
                        // mvnz Rx, Ry: Neu G != 0 thi Rx <- Ry
                        if (g_not_zero) begin
                            r_out = y_reg;
                            r_in  = x_reg;
                        end
                        done = 1'b1;
                    end

                    default: begin
                        done = 1'b1;
                    end
                endcase
            end

            T4: begin
                case (opcode)
                    OP_MVI: begin
                        // Buoc 2: Cho 1 chu ky de RAM chot dia chi cua hang so #D
                    end

                    OP_ADD: begin
                        // Buoc 2: Tinh A + Ry va luu vao G
                        r_out   = y_reg;
                        g_in    = 1'b1;
                        add_sub = 1'b0;
                    end

                    OP_SUB: begin
                        // Buoc 2: Tinh A - Ry va luu vao G
                        r_out   = y_reg;
                        g_in    = 1'b1;
                        add_sub = 1'b1;
                    end

                    OP_LD: begin
                        // Buoc 2: Cho 1 chu ky de RAM chot dia chi Ry
                    end

                    OP_ST: begin
                        // Buoc 2: Nap du lieu Rx vao DOUT va bat W_D = 1
                        // O canh len clock cuoi T4: DOUT <- Rx va W <- 1 (ADDR da co Ry)
                        r_out   = x_reg;
                        dout_in = 1'b1;
                        w_d     = 1'b1;
                    end

                    default: begin
                        done = 1'b1;
                    end
                endcase
            end

            T5: begin
                case (opcode)
                    OP_MVI: begin
                        // Buoc 3: #D da co tren DIN -> nap vao Rx
                        din_out = 1'b1;
                        r_in    = x_reg;
                        done    = 1'b1;
                    end

                    OP_ADD,
                    OP_SUB: begin
                        // Buoc 3: Chuyen ket qua tu G ve Rx
                        g_out = 1'b1;
                        r_in  = x_reg;
                        done  = 1'b1;
                    end

                    OP_LD: begin
                        // Buoc 3: Du lieu RAM[Ry] da co tren DIN -> nap vao Rx
                        din_out = 1'b1;
                        r_in    = x_reg;
                        done    = 1'b1;
                    end

                    OP_ST: begin
                        // Buoc 3: Trong suot T5, ADDR=Ry, DOUT=Rx, W=1.
                        // O canh len clock cuoi T5: RAM hoac LED ghi du lieu, W quay ve 0 (do w_d=0).
                        done = 1'b1;
                    end

                    default: begin
                        done = 1'b1;
                    end
                endcase
            end

            default: begin
                done = 1'b1;
            end
        endcase
    end

endmodule
