`timescale 1ns/1ps
module axi_perf_analyzer #(
    parameter DATA_WIDTH = 64
)(
    input  wire clk,
    input  wire rst_n,
    input  wire start,
    input  wire done,
    output reg [31:0] transaction_count,
    output reg [31:0] total_cycles
);
    always @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            transaction_count <= 0; total_cycles <= 0;
        end else begin
            if(start) total_cycles <= total_cycles + 1;
            if(done) transaction_count <= transaction_count +1;
        end
    end
endmodule
