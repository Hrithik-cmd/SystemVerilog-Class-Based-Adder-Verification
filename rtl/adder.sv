`timescale 1ns / 1ps
module adder(
    input logic [7:0] a,
    input logic [7:0] b,
    output logic [8:0] sum
    );
    
    always_comb begin
        sum = {1'b0, a} + {1'b0, b}; 
    end
endmodule
