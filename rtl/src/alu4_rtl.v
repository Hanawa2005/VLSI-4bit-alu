// =============================================================================
// rtl/src/alu4_rtl.v
//
// Mo hinh tham chieu hanh vi RTL (Behavioral Reference Model - kiem chung nguoc)
// cho mach ALU 4-bit full-custom top_alu4 (SKY130A).
//
// Anh xa cong logic voi .subckt top_alu4 trong verification/lvs/top_alu4_sch.spice:
//   - Input  A[3:0]      <-> A3, A2, A1, A0
//   - Input  B[3:0]      <-> B3, B2, B1, B0
//   - Input  S[2:0]      <-> S2, S1, S0
//   - Output Result[3:0] <-> Result3, Result2, Result1, Result0
//   - Output Cout        <-> Cout
//   (Bo qua VDD, GND la hai chan nguon cap transistor.)
// =============================================================================

`timescale 1ns / 1ps

module alu4_rtl (
    input  wire [3:0] A,
    input  wire [3:0] B,
    input  wire [2:0] S,
    output reg  [3:0] Result,
    output reg        Cout
);

    always @(*) begin
        Result = 4'b0000;
        Cout   = 1'b0;
        case (S)
            3'b000: begin
                // ADD: A + B (5-bit unsigned expansion)
                {Cout, Result} = {1'b0, A} + {1'b0, B};
            end
            3'b001: begin
                // SUB: A + ~B + 1 (Cout = 1 khi khong muon, A >= B)
                {Cout, Result} = {1'b0, A} + {1'b0, ~B} + 5'd1;
            end
            3'b010: begin
                // AND: logic bitwise, Cout gate ve 0
                Result = A & B;
                Cout   = 1'b0;
            end
            3'b011: begin
                // OR: logic bitwise, Cout gate ve 0
                Result = A | B;
                Cout   = 1'b0;
            end
            3'b100: begin
                // XOR: logic bitwise, Cout gate ve 0
                Result = A ^ B;
                Cout   = 1'b0;
            end
            3'b101: begin
                // NOT: ~A (doc lap voi B), Cout gate ve 0
                Result = ~A;
                Cout   = 1'b0;
            end
            3'b110: begin
                // SHL: dich trai 1 bit chen 0 vao LSB, khong day bit ra Cout
                Result = {A[2:0], 1'b0};
                Cout   = 1'b0;
            end
            3'b111: begin
                // SHR: dich phai logic 1 bit chen 0 vao MSB, Cout = 0
                Result = {1'b0, A[3:1]};
                Cout   = 1'b0;
            end
            default: begin
                Result = 4'b0000;
                Cout   = 1'b0;
            end
        endcase
    end

endmodule
