`timescale 1ns / 1ps

module csa_multiplier (
    input  [3:0] m,
    input  [3:0] q,
    output [7:0] p
);
    wire [3:0] mq0, mq1, mq2, mq3;

    mq_4bit u0 (.m(m), .q(q[0]), .mq(mq0));
    mq_4bit u1 (.m(m), .q(q[1]), .mq(mq1));
    mq_4bit u2 (.m(m), .q(q[2]), .mq(mq2));
    mq_4bit u3 (.m(m), .q(q[3]), .mq(mq3));

    wire s10, s11, s12, c10, c11, c12, c13;
    wire s20, s21, s22, c20, c21, c22, c23;
    wire s31, s32, s33, c30, c31, c32, c33;
    wire c41, c42;

    // --- Row 1 ---
    full_adder fa00 (.x(mq0[1]), .y(mq1[0]), .c_in(1'b0),   .s(p[1]), .c_out(c10));
    full_adder fa01 (.x(mq0[2]), .y(mq1[1]), .c_in(1'b0),   .s(s10),  .c_out(c11));
    full_adder fa02 (.x(mq0[3]), .y(mq1[2]), .c_in(1'b0),   .s(s11),  .c_out(c12));
    full_adder fa03 (.x(1'b0),   .y(mq1[3]), .c_in(1'b0),   .s(s12),  .c_out(c13));

    // --- Row 2 ---
    full_adder fa10 (.x(s10),    .y(mq2[0]), .c_in(c10),    .s(p[2]), .c_out(c20));
    full_adder fa11 (.x(s11),    .y(mq2[1]), .c_in(c11),    .s(s20),  .c_out(c21));
    full_adder fa12 (.x(s12),    .y(mq2[2]), .c_in(c12),    .s(s21),  .c_out(c22));
    full_adder fa13 (.x(c13),    .y(mq2[3]), .c_in(1'b0),   .s(s22),  .c_out(c23));

    // --- Row 3 ---
    full_adder fa20 (.x(s20),    .y(mq3[0]), .c_in(c20),    .s(p[3]), .c_out(c30));
    full_adder fa21 (.x(s21),    .y(mq3[1]), .c_in(c21),    .s(s31),  .c_out(c31));
    full_adder fa22 (.x(s22),    .y(mq3[2]), .c_in(c22),    .s(s32),  .c_out(c32));
    full_adder fa23 (.x(c23),    .y(mq3[3]), .c_in(1'b0),   .s(s33),  .c_out(c33));

    // --- Ripple Carry Vector Addition (Final Stage for p[4]-p[7]) ---
    full_adder fa31 (.x(s31),    .y(c30),    .c_in(1'b0),   .s(p[4]), .c_out(c41));
    full_adder fa32 (.x(s32),    .y(c31),    .c_in(c41),    .s(p[5]), .c_out(c42));
    full_adder fa33 (.x(s33),    .y(c32),    .c_in(c42),    .s(p[6]), .c_out(p[7]));

    // LSB direct connection
    assign p[0] = mq0[0];

endmodule