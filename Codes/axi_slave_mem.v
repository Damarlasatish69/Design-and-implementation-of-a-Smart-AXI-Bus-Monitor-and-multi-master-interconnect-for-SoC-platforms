`timescale 1ns/1ps
module axi_slave_mem #(
    parameter DATA_WIDTH = 64,
    parameter ADDR_WIDTH = 32,
    parameter ID_WIDTH   = 4,
    parameter MEM_DEPTH  = 1024
)(
    input  wire clk,
    input  wire rst_n,
    input  wire [ID_WIDTH-1:0] awid,
    input  wire [ADDR_WIDTH-1:0] awaddr,
    input  wire [7:0] awlen,
    input  wire [1:0] awburst,
    input  wire [2:0] awsize,
    input  wire awvalid,
    output reg awready,
    input  wire [DATA_WIDTH-1:0] wdata,
    input  wire [DATA_WIDTH/8-1:0] wstrb,
    input  wire wlast,
    input  wire wvalid,
    output reg wready,
    output reg [ID_WIDTH-1:0] bid,
    output reg [1:0] bresp,
    output reg bvalid,
    input  wire bready,
    input  wire [ID_WIDTH-1:0] arid,
    input  wire [ADDR_WIDTH-1:0] araddr,
    input  wire [7:0] arlen,
    input  wire [1:0] arburst,
    input  wire [2:0] arsize,
    input  wire arvalid,
    output reg arready,
    output reg [ID_WIDTH-1:0] rid,
    output reg [DATA_WIDTH-1:0] rdata,
    output reg [1:0] rresp,
    output reg rlast,
    output reg rvalid,
    input  wire rready
);
    reg [DATA_WIDTH-1:0] mem [0:MEM_DEPTH-1];

   integer i;

always @(posedge clk) begin
    if (!rst_n) begin
        awready <= 0; wready <= 0; bvalid <= 0; arready <= 0; rvalid <= 0;
    end else begin
        awready <= 1;
        wready  <= 1;

        // Write burst
        if (awvalid && wvalid && wready) begin
            for (i = 0; i <= awlen; i = i + 1) begin
                mem[awaddr[11:0] + i] <= wdata; // simple burst
            end
            bid <= awid; bresp <= 2'b00; bvalid <= 1;
        end else if (bready) bvalid <= 0;

        // Read burst
        arready <= 1;
        if (arvalid && arready) begin
            for (i = 0; i <= arlen; i = i + 1) begin
                rdata <= mem[araddr[11:0] + i]; 
            end
            rid <= arid; rresp <= 2'b00; rlast <= 1; rvalid <= 1;
        end else if (rready) rvalid <= 0;
    end
end
endmodule