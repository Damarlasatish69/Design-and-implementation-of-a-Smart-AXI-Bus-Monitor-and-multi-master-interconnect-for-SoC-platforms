`timescale 1ns/1ps
module perf_to_uart #(
    parameter DATA_WIDTH = 64
)(
    input  wire clk,
    input  wire rst_n,
    input  wire [31:0] total_reads,
    input  wire [31:0] total_writes,
    input  wire [31:0] avg_read_latency,
    input  wire [31:0] avg_write_latency,
    input  wire [31:0] error_count,
    output wire uart_tx
);

    // For simulation/demo: just tie uart_tx high
    assign uart_tx = 1'b1;

    // Optional: you can implement a proper UART serializer to transmit metrics
endmodule
