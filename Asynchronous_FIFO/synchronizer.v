`timescale 1ns / 1ps
// ------------------------------
// Module: synchronizer
// Description: Two-stage flip-flop synchronizer for CDC (Clock Domain Crossing)
// ------------------------------

module synchronizer #(
    parameter width = 4
)(
    output reg [width-1:0] q2,     // Output of second flip-flop (stable synchronized output)
    input [width-1:0] din,         // Asynchronous input to be synchronized
    input clk,                     // Clock to which input will be synchronized
    input rst_n                    // Active-low reset
);

    reg [width-1:0] q1; // First stage of synchronization

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            {q2, q1} <= 0;        // Reset both flip-flop stages
        else
            {q2, q1} <= {q1, din}; // Shift the input through two flip-flops
    end

endmodule
