`timescale 1ns / 1ps

module simple_calc (
    input  [3:0] x,
    input  [3:0] y,
    input  [1:0] op_sel,
    output [7:0] result,
    output       carry_out,
    output       overflow
);

    wire [3:0] add_sub_res;
    wire [7:0] mult_res;

    // Instantiate 4-bit Adder/Subtractor
    adder_subtractor #(.n(4)) add_sub_inst (
        .x(x),
        .y(y),
        .add_n(op_sel[0]),   // 0 for add, 1 for subtract
        .s(add_sub_res),
        .c_out(carry_out),
        .overflow(overflow)
    );

    // Instantiate 4-bit CSA Multiplier
    csa_multiplier mult_inst (
        .m(x),
        .q(y),
        .p(mult_res)
    );

    // Instantiate 2x1 8-bit MUX
    mux_2x1_8bit mux_inst (
        .x({4'b0000, add_sub_res}), // MUX Input 0 (Add/Sub result)
        .y(mult_res),               // MUX Input 1 (Multiplier result)
        .s(op_sel[1]),              // MUX Select line
        .m(result)                  // MUX Output
    );

endmodule