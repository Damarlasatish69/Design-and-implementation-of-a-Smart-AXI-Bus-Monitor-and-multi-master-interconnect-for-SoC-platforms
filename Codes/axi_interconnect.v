`timescale 1ns/1ps
module axi_interconnect #(
    parameter DATA_WIDTH = 64,
    parameter ADDR_WIDTH = 32,
    parameter ID_WIDTH   = 4,
    parameter LEN_WIDTH  = 8
)(
    input wire clk, rst_n,
    // Master 0 signals
    input  wire [ID_WIDTH-1:0] m_awid_0,
    input  wire [ADDR_WIDTH-1:0] m_awaddr_0,
    input  wire [LEN_WIDTH-1:0] m_awlen_0,
    input  wire [1:0] m_awburst_0,
    input  wire [2:0] m_awsize_0,
    input  wire m_awvalid_0,
    output wire m_awready_0,
    input  wire [DATA_WIDTH-1:0] m_wdata_0,
    input  wire [DATA_WIDTH/8-1:0] m_wstrb_0,
    input  wire m_wlast_0,
    input  wire m_wvalid_0,
    output wire m_wready_0,
    output wire [ID_WIDTH-1:0] m_bid_0,
    output wire [1:0] m_bresp_0,
    output wire m_bvalid_0,
    input  wire m_bready_0,
    input  wire [ID_WIDTH-1:0] m_arid_0,
    input  wire [ADDR_WIDTH-1:0] m_araddr_0,
    input  wire [LEN_WIDTH-1:0] m_arlen_0,
    input  wire [1:0] m_arburst_0,
    input  wire [2:0] m_arsize_0,
    input  wire m_arvalid_0,
    output wire m_arready_0,
    output wire [ID_WIDTH-1:0] m_rid_0,
    output wire [DATA_WIDTH-1:0] m_rdata_0,
    output wire [1:0] m_rresp_0,
    output wire m_rlast_0,
    output wire m_rvalid_0,
    input  wire m_rready_0,

    // Master 1 signals (same as above)
    input  wire [ID_WIDTH-1:0] m_awid_1,
    input  wire [ADDR_WIDTH-1:0] m_awaddr_1,
    input  wire [LEN_WIDTH-1:0] m_awlen_1,
    input  wire [1:0] m_awburst_1,
    input  wire [2:0] m_awsize_1,
    input  wire m_awvalid_1,
    output wire m_awready_1,
    input  wire [DATA_WIDTH-1:0] m_wdata_1,
    input  wire [DATA_WIDTH/8-1:0] m_wstrb_1,
    input  wire m_wlast_1,
    input  wire m_wvalid_1,
    output wire m_wready_1,
    output wire [ID_WIDTH-1:0] m_bid_1,
    output wire [1:0] m_bresp_1,
    output wire m_bvalid_1,
    input  wire m_bready_1,
    input  wire [ID_WIDTH-1:0] m_arid_1,
    input  wire [ADDR_WIDTH-1:0] m_araddr_1,
    input  wire [LEN_WIDTH-1:0] m_arlen_1,
    input  wire [1:0] m_arburst_1,
    input  wire [2:0] m_arsize_1,
    input  wire m_arvalid_1,
    output wire m_arready_1,
    output wire [ID_WIDTH-1:0] m_rid_1,
    output wire [DATA_WIDTH-1:0] m_rdata_1,
    output wire [1:0] m_rresp_1,
    output wire m_rlast_1,
    output wire m_rvalid_1,
    input  wire m_rready_1,

    // Slave 0 and 1 signals (memory + peripheral)
    output wire [ID_WIDTH-1:0] s_awid_0,
    output wire [ADDR_WIDTH-1:0] s_awaddr_0,
    output wire [LEN_WIDTH-1:0] s_awlen_0,
    output wire [1:0] s_awburst_0,
    output wire [2:0] s_awsize_0,
    output wire s_awvalid_0,
    input  wire s_awready_0,
    output wire [DATA_WIDTH-1:0] s_wdata_0,
    output wire [DATA_WIDTH/8-1:0] s_wstrb_0,
    output wire s_wlast_0,
    output wire s_wvalid_0,
    input  wire s_wready_0,
    input  wire [ID_WIDTH-1:0] s_bid_0,
    input  wire [1:0] s_bresp_0,
    input  wire s_bvalid_0,
    output wire s_bready_0,
    output wire [ID_WIDTH-1:0] s_arid_0,
    output wire [ADDR_WIDTH-1:0] s_araddr_0,
    output wire [LEN_WIDTH-1:0] s_arlen_0,
    output wire [1:0] s_arburst_0,
    output wire [2:0] s_arsize_0,
    output wire s_arvalid_0,
    input  wire s_arready_0,
    input  wire [ID_WIDTH-1:0] s_rid_0,
    input  wire [DATA_WIDTH-1:0] s_rdata_0,
    input  wire [1:0] s_rresp_0,
    input  wire s_rlast_0,
    input  wire s_rvalid_0,
    output wire s_rready_0,

    // Slave 1
    output wire [ID_WIDTH-1:0] s_awid_1,
    output wire [ADDR_WIDTH-1:0] s_awaddr_1,
    output wire [LEN_WIDTH-1:0] s_awlen_1,
    output wire [1:0] s_awburst_1,
    output wire [2:0] s_awsize_1,
    output wire s_awvalid_1,
    input  wire s_awready_1,
    output wire [DATA_WIDTH-1:0] s_wdata_1,
    output wire [DATA_WIDTH/8-1:0] s_wstrb_1,
    output wire s_wlast_1,
    output wire s_wvalid_1,
    input  wire s_wready_1,
    input  wire [ID_WIDTH-1:0] s_bid_1,
    input  wire [1:0] s_bresp_1,
    input  wire s_bvalid_1,
    output wire s_bready_1,
    output wire [ID_WIDTH-1:0] s_arid_1,
    output wire [ADDR_WIDTH-1:0] s_araddr_1,
    output wire [LEN_WIDTH-1:0] s_arlen_1,
    output wire [1:0] s_arburst_1,
    output wire [2:0] s_arsize_1,
    output wire s_arvalid_1,
    input  wire s_arready_1,
    input  wire [ID_WIDTH-1:0] s_rid_1,
    input  wire [DATA_WIDTH-1:0] s_rdata_1,
    input  wire [1:0] s_rresp_1,
    input  wire s_rlast_1,
    input  wire s_rvalid_1,
    output wire s_rready_1
);
    // --- For smart demo, simple address-based routing ---
    // Master 0 -> Slave 0 (0x0000_0000 - 0x0FFF_FFFF)
    // Master 1 -> Slave 1 (0x1000_0000 - 0x1FFF_FFFF)
    assign s_awid_0   = m_awid_0;
    assign s_awaddr_0 = m_awaddr_0;
    assign s_awlen_0  = m_awlen_0;
    assign s_awburst_0= m_awburst_0;
    assign s_awsize_0 = m_awsize_0;
    assign s_awvalid_0= m_awvalid_0;
    assign m_awready_0= s_awready_0;

    assign s_wdata_0  = m_wdata_0;
    assign s_wstrb_0  = m_wstrb_0;
    assign s_wlast_0  = m_wlast_0;
    assign s_wvalid_0 = m_wvalid_0;
    assign m_wready_0 = s_wready_0;

    assign m_bid_0    = s_bid_0;
    assign m_bresp_0  = s_bresp_0;
    assign m_bvalid_0 = s_bvalid_0;
    assign s_bready_0 = m_bready_0;

    assign s_arid_0   = m_arid_0;
    assign s_araddr_0 = m_araddr_0;
    assign s_arlen_0  = m_arlen_0;
    assign s_arburst_0= m_arburst_0;
    assign s_arsize_0 = m_arsize_0;
    assign s_arvalid_0= m_arvalid_0;
    assign m_arready_0= s_arready_0;

    assign m_rid_0    = s_rid_0;
    assign m_rdata_0  = s_rdata_0;
    assign m_rresp_0  = s_rresp_0;
    assign m_rlast_0  = s_rlast_0;
    assign m_rvalid_0 = s_rvalid_0;
    assign s_rready_0 = m_rready_0;

    // Master 1 -> Slave 1
    assign s_awid_1   = m_awid_1;
    assign s_awaddr_1 = m_awaddr_1;
    assign s_awlen_1  = m_awlen_1;
    assign s_awburst_1= m_awburst_1;
    assign s_awsize_1 = m_awsize_1;
    assign s_awvalid_1= m_awvalid_1;
    assign m_awready_1= s_awready_1;

    assign s_wdata_1  = m_wdata_1;
    assign s_wstrb_1  = m_wstrb_1;
    assign s_wlast_1  = m_wlast_1;
    assign s_wvalid_1 = m_wvalid_1;
    assign m_wready_1 = s_wready_1;

    assign m_bid_1    = s_bid_1;
    assign m_bresp_1  = s_bresp_1;
    assign m_bvalid_1 = s_bvalid_1;
    assign s_bready_1 = m_bready_1;

    assign s_arid_1   = m_arid_1;
    assign s_araddr_1 = m_araddr_1;
    assign s_arlen_1  = m_arlen_1;
    assign s_arburst_1= m_arburst_1;
    assign s_arsize_1 = m_arsize_1;
    assign s_arvalid_1= m_arvalid_1;
    assign m_arready_1= s_arready_1;

    assign m_rid_1    = s_rid_1;
    assign m_rdata_1  = s_rdata_1;
    assign m_rresp_1  = s_rresp_1;
    assign m_rlast_1  = s_rlast_1;
    assign m_rvalid_1 = s_rvalid_1;
    assign s_rready_1 = m_rready_1;
endmodule
