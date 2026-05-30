`timescale 1ns/1ps
module led_status(
    input  wire clk,
    input  wire rst_n,
    input  wire protocol_error,
    input  wire activity,
    output reg [3:0] leds
);
    always @(posedge clk or negedge rst_n) begin
        if(!rst_n) leds <= 0;
        else leds <= {protocol_error, activity, 2'b00};
    end
endmodule
