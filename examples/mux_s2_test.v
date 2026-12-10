`timescale 1ns / 1ps

// Acquisition Point 1 / Tap 1 -> TMUX1104 S2
// EN = 1 at board level
// A1 = 0
// A0 = 1

module mux_s2_test (
    output wire mux_a0,
    output wire mux_a1
);
    assign mux_a1 = 1'b0;
    assign mux_a0 = 1'b1;
endmodule
