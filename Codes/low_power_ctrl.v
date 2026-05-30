`timescale 1ns/1ps
module low_power_ctrl(
    input  wire clk_in,
    input  wire enable,
    output wire clk_out
);
    assign clk_out = clk_in & enable; // simple gating
endmodule
