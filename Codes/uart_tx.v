`timescale 1ns/1ps
module uart_tx #(
    parameter CLK_FREQ = 100_000_000,
    parameter BAUD     = 115200
)(
    input  wire clk,
    input  wire rst_n,
    input  wire [7:0] data_in,
    input  wire send,
    output reg tx,
    output reg busy
);
    localparam DIV = CLK_FREQ / BAUD;
    reg [15:0] cnt;
    reg [3:0] bit_idx;
    reg [9:0] shift_reg;

    always @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            tx <= 1; busy <= 0; cnt <= 0; bit_idx <= 0;
        end else begin
            if(send && !busy) begin
                shift_reg <= {1'b1, data_in, 1'b0}; // start+data+stop
                busy <= 1; cnt <= 0; bit_idx <=0;
            end else if(busy) begin
                if(cnt==DIV-1) begin
                    cnt <=0;
                    tx <= shift_reg[bit_idx];
                    bit_idx <= bit_idx +1;
                    if(bit_idx==9) busy <= 0;
                end else cnt <= cnt +1;
            end
        end
    end
endmodule
