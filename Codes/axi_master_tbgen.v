`timescale 1ns/1ps
module axi_master_tbgen #(
    parameter DATA_WIDTH = 64,
    parameter ADDR_WIDTH = 32,
    parameter ID_WIDTH   = 4,
    parameter LEN_WIDTH  = 8
)(
    input  wire clk,
    input  wire rst_n,
    input  wire [31:0] master_id, // used for ID generation

    // AW
    output reg [ID_WIDTH-1:0] awid,
    output reg [ADDR_WIDTH-1:0] awaddr,
    output reg [LEN_WIDTH-1:0] awlen,
    output reg [1:0] awburst,
    output reg [2:0] awsize,
    output reg       awvalid,
    input  wire       awready,
    // W
    output reg [DATA_WIDTH-1:0] wdata,
    output reg [DATA_WIDTH/8-1:0] wstrb,
    output reg       wlast,
    output reg       wvalid,
    input  wire       wready,
    // B
    input  wire [ID_WIDTH-1:0] bid,
    input  wire [1:0] bresp,
    input  wire       bvalid,
    output reg       bready,
    // AR
    output reg [ID_WIDTH-1:0] arid,
    output reg [ADDR_WIDTH-1:0] araddr,
    output reg [LEN_WIDTH-1:0] arlen,
    output reg [1:0] arburst,
    output reg [2:0] arsize,
    output reg       arvalid,
    input  wire       arready,
    // R
    input  wire [ID_WIDTH-1:0] rid,
    input  wire [DATA_WIDTH-1:0] rdata,
    input  wire [1:0] rresp,
    input  wire       rlast,
    input  wire       rvalid,
    output reg       rready
);

    // Simple internal state machine to issue periodic writes and reads
    localparam IDLE = 0, WRITE_ADDR = 1, WRITE_DATA = 2, WAIT_B = 3, READ_ADDR = 4, WAIT_R = 5;
    reg [2:0] state;
    reg [7:0] beat_cnt;

    // initialize
    integer seed;
    initial begin
        seed = 123 + master_id;
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= IDLE;
            awvalid <= 0; wvalid <= 0; bready <= 0; arvalid <= 0; rready <= 0;
            awid <= 0; arid <= 0;
            awaddr <= 0; araddr <= 0;
            awlen <= 0; arlen <= 0;
            wdata <= 0;
            beat_cnt <= 0;
        end else begin
            case (state)
                IDLE: begin
                    // after some cycles, start a write
                    if ($urandom(seed) % 50 == 0) begin
                        awid <= master_id[ID_WIDTH-1:0];
                        awaddr <= ($urandom(seed) % 256) << 3;
                        awlen <= 0; // single beat
                        awburst <= 2'b01; // INCR
                        awsize <= (DATA_WIDTH == 64) ? 3'd3 : 3'd4; // 8 bytes -> 3, 16 bytes -> 4
                        awvalid <= 1;
                        state <= WRITE_ADDR;
                    end
                end
                WRITE_ADDR: begin
                    if (awready && awvalid) begin
                        awvalid <= 0;
                        // prepare data
                        wdata <= {$urandom(seed), $urandom(seed)}; // combine randomness
                        wstrb <= { (DATA_WIDTH/8){1'b1} };
                        wlast <= 1;
                        wvalid <= 1;
                        state <= WRITE_DATA;
                    end
                end
                WRITE_DATA: begin
                    if (wready && wvalid) begin
                        wvalid <= 0;
                        wlast <= 0;
                        bready <= 1;
                        state <= WAIT_B;
                    end
                end
                WAIT_B: begin
                    if (bvalid && bready) begin
                        bready <= 0;
                        state <= READ_ADDR;
                    end
                end
                READ_ADDR: begin
                    arid <= master_id[ID_WIDTH-1:0];
                    araddr <= ($urandom(seed) % 256) << 3;
                    arlen <= 0;
                    arburst <= 2'b01;
                    arsize <= (DATA_WIDTH == 64) ? 3'd3 : 3'd4;
                    arvalid <= 1;
                    state <= WAIT_R;
                end
                WAIT_R: begin
                    if (arready && arvalid) begin
                        arvalid <= 0;
                        rready <= 1;
                    end
                    if (rvalid && rready) begin
                        rready <= 0;
                        state <= IDLE;
                    end
                end
            endcase
        end
    end

endmodule
