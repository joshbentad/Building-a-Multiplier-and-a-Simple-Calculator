`timescale 1ns / 1ps

module csa_multiplier_tb;
    reg  [3:0] m;
    reg  [3:0] q;
    wire [7:0] p;

    // Unit Under Test (UUT)
    csa_multiplier uut (
        .m(m),
        .q(q),
        .p(p)
    );

    initial begin
        #60 $finish;
    end

    initial begin
        // Test 1: 14 x 11 (m = 14, q = 11)
        m = 4'd14; q = 4'd11; #10;

        // Test 2: 9 x 5 (m = 9, q = 5)
        m = 4'd9;  q = 4'd5;  #10;
        
        
        m = 4'd7;  q = 4'd3;  #10;
    end
endmodule
