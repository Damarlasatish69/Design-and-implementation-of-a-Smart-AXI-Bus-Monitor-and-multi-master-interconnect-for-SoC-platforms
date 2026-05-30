/*`timescale 1ns/1ps
module top_axi_soc #(
    parameter DATA_WIDTH = 64,      // set 64 or 128
    parameter ADDR_WIDTH = 32,
    parameter ID_WIDTH   = 4,
    parameter LEN_WIDTH  = 8,       // AWLEN/ARLEN width (AXI4: 8)
    parameter NUM_MASTERS = 2,
    parameter NUM_SLAVES  = 2
)(
    input  wire clk,
    input  wire rst_n,
    // optional: UART pins for debug
    output wire uart_tx,
    output wire [3:0] leds
);

    // --- Master / Slave AXI ports (flattened for 2 masters, 2 slaves)
    // Masters: we'll instantiate master stimulus modules that drive AXI signals
    // For simplicity we'll pack master channels into arrays per master index.

    // Master 0 AW channel
    wire [ID_WIDTH-1:0] m0_awid;
    wire [ADDR_WIDTH-1:0] m0_awaddr;
    wire [LEN_WIDTH-1:0] m0_awlen;
    wire [1:0] m0_awburst;
    wire [2:0] m0_awsize;
    wire       m0_awvalid;
    wire       m0_awready;

    wire [DATA_WIDTH-1:0] m0_wdata;
    wire [DATA_WIDTH/8-1:0] m0_wstrb;
    wire       m0_wlast;
    wire       m0_wvalid;
    wire       m0_wready;

    wire [ID_WIDTH-1:0] m0_bid;
    wire [1:0] m0_bresp;
    wire       m0_bvalid;
    wire       m0_bready;

    wire [ID_WIDTH-1:0] m0_arid;
    wire [ADDR_WIDTH-1:0] m0_araddr;
    wire [LEN_WIDTH-1:0] m0_arlen;
    wire [1:0] m0_arburst;
    wire [2:0] m0_arsize;
    wire       m0_arvalid;
    wire       m0_arready;

    wire [ID_WIDTH-1:0] m0_rid;
    wire [DATA_WIDTH-1:0] m0_rdata;
    wire [1:0] m0_rresp;
    wire       m0_rlast;
    wire       m0_rvalid;
    wire       m0_rready;

    // Master 1 (same signals)
    wire [ID_WIDTH-1:0] m1_awid;
    wire [ADDR_WIDTH-1:0] m1_awaddr;
    wire [LEN_WIDTH-1:0] m1_awlen;
    wire [1:0] m1_awburst;
    wire [2:0] m1_awsize;
    wire       m1_awvalid;
    wire       m1_awready;

    wire [DATA_WIDTH-1:0] m1_wdata;
    wire [DATA_WIDTH/8-1:0] m1_wstrb;
    wire       m1_wlast;
    wire       m1_wvalid;
    wire       m1_wready;

    wire [ID_WIDTH-1:0] m1_bid;
    wire [1:0] m1_bresp;
    wire       m1_bvalid;
    wire       m1_bready;

    wire [ID_WIDTH-1:0] m1_arid;
    wire [ADDR_WIDTH-1:0] m1_araddr;
    wire [LEN_WIDTH-1:0] m1_arlen;
    wire [1:0] m1_arburst;
    wire [2:0] m1_arsize;
    wire       m1_arvalid;
    wire       m1_arready;

    wire [ID_WIDTH-1:0] m1_rid;
    wire [DATA_WIDTH-1:0] m1_rdata;
    wire [1:0] m1_rresp;
    wire       m1_rlast;
    wire       m1_rvalid;
    wire       m1_rready;

    // Slave interfaces (slave 0 and slave 1)
    // Slave 0 (memory) AW channel inputs
    wire [ID_WIDTH-1:0] s0_awid;
    wire [ADDR_WIDTH-1:0] s0_awaddr;
    wire [LEN_WIDTH-1:0] s0_awlen;
    wire [1:0] s0_awburst;
    wire [2:0] s0_awsize;
    wire       s0_awvalid;
    wire       s0_awready;

    wire [DATA_WIDTH-1:0] s0_wdata;
    wire [DATA_WIDTH/8-1:0] s0_wstrb;
    wire       s0_wlast;
    wire       s0_wvalid;
    wire       s0_wready;

    wire [ID_WIDTH-1:0] s0_bid;
    wire [1:0] s0_bresp;
    wire       s0_bvalid;
    wire       s0_bready;

    wire [ID_WIDTH-1:0] s0_arid;
    wire [ADDR_WIDTH-1:0] s0_araddr;
    wire [LEN_WIDTH-1:0] s0_arlen;
    wire [1:0] s0_arburst;
    wire [2:0] s0_arsize;
    wire       s0_arvalid;
    wire       s0_arready;

    wire [ID_WIDTH-1:0] s0_rid;
    wire [DATA_WIDTH-1:0] s0_rdata;
    wire [1:0] s0_rresp;
    wire       s0_rlast;
    wire       s0_rvalid;
    wire       s0_rready;

    // Slave 1 (peripheral) signals (same shape)
    wire [ID_WIDTH-1:0] s1_awid;
    wire [ADDR_WIDTH-1:0] s1_awaddr;
    wire [LEN_WIDTH-1:0] s1_awlen;
    wire [1:0] s1_awburst;
    wire [2:0] s1_awsize;
    wire       s1_awvalid;
    wire       s1_awready;

    wire [DATA_WIDTH-1:0] s1_wdata;
    wire [DATA_WIDTH/8-1:0] s1_wstrb;
    wire       s1_wlast;
    wire       s1_wvalid;
    wire       s1_wready;

    wire [ID_WIDTH-1:0] s1_bid;
    wire [1:0] s1_bresp;
    wire       s1_bvalid;
    wire       s1_bready;

    wire [ID_WIDTH-1:0] s1_arid;
    wire [ADDR_WIDTH-1:0] s1_araddr;
    wire [LEN_WIDTH-1:0] s1_arlen;
    wire [1:0] s1_arburst;
    wire [2:0] s1_arsize;
    wire       s1_arvalid;
    wire       s1_arready;

    wire [ID_WIDTH-1:0] s1_rid;
    wire [DATA_WIDTH-1:0] s1_rdata;
    wire [1:0] s1_rresp;
    wire       s1_rlast;
    wire       s1_rvalid;
    wire       s1_rready;

    // --- Instantiate 2 masters (for simulation/demo) ---
    axi_master_tbgen #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .ID_WIDTH(ID_WIDTH),
        .LEN_WIDTH(LEN_WIDTH)
    ) master0 (
        .clk(clk), .rst_n(rst_n),
        // AW
        .awid(m0_awid), .awaddr(m0_awaddr), .awlen(m0_awlen),
        .awburst(m0_awburst), .awsize(m0_awsize), .awvalid(m0_awvalid), .awready(m0_awready),
        // W
        .wdata(m0_wdata), .wstrb(m0_wstrb), .wlast(m0_wlast), .wvalid(m0_wvalid), .wready(m0_wready),
        // B
        .bid(m0_bid), .bresp(m0_bresp), .bvalid(m0_bvalid), .bready(m0_bready),
        // AR
        .arid(m0_arid), .araddr(m0_araddr), .arlen(m0_arlen),
        .arburst(m0_arburst), .arsize(m0_arsize), .arvalid(m0_arvalid), .arready(m0_arready),
        // R
        .rid(m0_rid), .rdata(m0_rdata), .rresp(m0_rresp), .rlast(m0_rlast), .rvalid(m0_rvalid), .rready(m0_rready),
        .master_id(0)
    );

    axi_master_tbgen #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .ID_WIDTH(ID_WIDTH),
        .LEN_WIDTH(LEN_WIDTH)
    ) master1 (
        .clk(clk), .rst_n(rst_n),
        .awid(m1_awid), .awaddr(m1_awaddr), .awlen(m1_awlen),
        .awburst(m1_awburst), .awsize(m1_awsize), .awvalid(m1_awvalid), .awready(m1_awready),
        .wdata(m1_wdata), .wstrb(m1_wstrb), .wlast(m1_wlast), .wvalid(m1_wvalid), .wready(m1_wready),
        .bid(m1_bid), .bresp(m1_bresp), .bvalid(m1_bvalid), .bready(m1_bready),
        .arid(m1_arid), .araddr(m1_araddr), .arlen(m1_arlen),
        .arburst(m1_arburst), .arsize(m1_arsize), .arvalid(m1_arvalid), .arready(m1_arready),
        .rid(m1_rid), .rdata(m1_rdata), .rresp(m1_rresp), .rlast(m1_rlast), .rvalid(m1_rvalid), .rready(m1_rready),
        .master_id(1)
    );

    // --- Interconnect --- routes master channels to slaves
    axi_interconnect #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .ID_WIDTH(ID_WIDTH),
        .LEN_WIDTH(LEN_WIDTH)
    ) intercon (
        .clk(clk), .rst_n(rst_n),
        // Master 0 ports
        .m_awid_0(m0_awid), .m_awaddr_0(m0_awaddr), .m_awlen_0(m0_awlen), .m_awburst_0(m0_awburst), .m_awsize_0(m0_awsize), .m_awvalid_0(m0_awvalid), .m_awready_0(m0_awready),
        .m_wdata_0(m0_wdata), .m_wstrb_0(m0_wstrb), .m_wlast_0(m0_wlast), .m_wvalid_0(m0_wvalid), .m_wready_0(m0_wready),
        .m_bid_0(m0_bid), .m_bresp_0(m0_bresp), .m_bvalid_0(m0_bvalid), .m_bready_0(m0_bready),
        .m_arid_0(m0_arid), .m_araddr_0(m0_araddr), .m_arlen_0(m0_arlen), .m_arburst_0(m0_arburst), .m_arsize_0(m0_arsize), .m_arvalid_0(m0_arvalid), .m_arready_0(m0_arready),
        .m_rid_0(m0_rid), .m_rdata_0(m0_rdata), .m_rresp_0(m0_rresp), .m_rlast_0(m0_rlast), .m_rvalid_0(m0_rvalid), .m_rready_0(m0_rready),
        // Master 1 ports
        .m_awid_1(m1_awid), .m_awaddr_1(m1_awaddr), .m_awlen_1(m1_awlen), .m_awburst_1(m1_awburst), .m_awsize_1(m1_awsize), .m_awvalid_1(m1_awvalid), .m_awready_1(m1_awready),
        .m_wdata_1(m1_wdata), .m_wstrb_1(m1_wstrb), .m_wlast_1(m1_wlast), .m_wvalid_1(m1_wvalid), .m_wready_1(m1_wready),
        .m_bid_1(m1_bid), .m_bresp_1(m1_bresp), .m_bvalid_1(m1_bvalid), .m_bready_1(m1_bready),
        .m_arid_1(m1_arid), .m_araddr_1(m1_araddr), .m_arlen_1(m1_arlen), .m_arburst_1(m1_arburst), .m_arsize_1(m1_arsize), .m_arvalid_1(m1_arvalid), .m_arready_1(m1_arready),
        .m_rid_1(m1_rid), .m_rdata_1(m1_rdata), .m_rresp_1(m1_rresp), .m_rlast_1(m1_rlast), .m_rvalid_1(m1_rvalid), .m_rready_1(m1_rready),

        // Slave 0 ports (memory)
        .s_awid_0(s0_awid), .s_awaddr_0(s0_awaddr), .s_awlen_0(s0_awlen), .s_awburst_0(s0_awburst), .s_awsize_0(s0_awsize), .s_awvalid_0(s0_awvalid), .s_awready_0(s0_awready),
        .s_wdata_0(s0_wdata), .s_wstrb_0(s0_wstrb), .s_wlast_0(s0_wlast), .s_wvalid_0(s0_wvalid), .s_wready_0(s0_wready),
        .s_bid_0(s0_bid), .s_bresp_0(s0_bresp), .s_bvalid_0(s0_bvalid), .s_bready_0(s0_bready),
        .s_arid_0(s0_arid), .s_araddr_0(s0_araddr), .s_arlen_0(s0_arlen), .s_arburst_0(s0_arburst), .s_arsize_0(s0_arsize), .s_arvalid_0(s0_arvalid), .s_arready_0(s0_arready),
        .s_rid_0(s0_rid), .s_rdata_0(s0_rdata), .s_rresp_0(s0_rresp), .s_rlast_0(s0_rlast), .s_rvalid_0(s0_rvalid), .s_rready_0(s0_rready),

        // Slave 1 ports (peripheral)
        .s_awid_1(s1_awid), .s_awaddr_1(s1_awaddr), .s_awlen_1(s1_awlen), .s_awburst_1(s1_awburst), .s_awsize_1(s1_awsize), .s_awvalid_1(s1_awvalid), .s_awready_1(s1_awready),
        .s_wdata_1(s1_wdata), .s_wstrb_1(s1_wstrb), .s_wlast_1(s1_wlast), .s_wvalid_1(s1_wvalid), .s_wready_1(s1_wready),
        .s_bid_1(s1_bid), .s_bresp_1(s1_bresp), .s_bvalid_1(s1_bvalid), .s_bready_1(s1_bready),
        .s_arid_1(s1_arid), .s_araddr_1(s1_araddr), .s_arlen_1(s1_arlen), .s_arburst_1(s1_arburst), .s_arsize_1(s1_arsize), .s_arvalid_1(s1_arvalid), .s_arready_1(s1_arready),
        .s_rid_1(s1_rid), .s_rdata_1(s1_rdata), .s_rresp_1(s1_rresp), .s_rlast_1(s1_rlast), .s_rvalid_1(s1_rvalid), .s_rready_1(s1_rready)
    );

    // --- Slave memory and peripheral ---
    axi_slave_mem #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .ID_WIDTH(ID_WIDTH),
        .MEM_DEPTH(1024)
    ) sram0 (
        .clk(clk), .rst_n(rst_n),
        // connect to interconnect slave 0 ports
        .awid(s0_awid), .awaddr(s0_awaddr), .awlen(s0_awlen), .awburst(s0_awburst), .awsize(s0_awsize), .awvalid(s0_awvalid), .awready(s0_awready),
        .wdata(s0_wdata), .wstrb(s0_wstrb), .wlast(s0_wlast), .wvalid(s0_wvalid), .wready(s0_wready),
        .bid(s0_bid), .bresp(s0_bresp), .bvalid(s0_bvalid), .bready(s0_bready),
        .arid(s0_arid), .araddr(s0_araddr), .arlen(s0_arlen), .arburst(s0_arburst), .arsize(s0_arsize), .arvalid(s0_arvalid), .arready(s0_arready),
        .rid(s0_rid), .rdata(s0_rdata), .rresp(s0_rresp), .rlast(s0_rlast), .rvalid(s0_rvalid), .rready(s0_rready)
    );

    // Slave 1 is a simple peripheral that echoes data (for demo)
    axi_slave_mem #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .ID_WIDTH(ID_WIDTH),
        .MEM_DEPTH(256)
    ) periph1 (
        .clk(clk), .rst_n(rst_n),
        .awid(s1_awid), .awaddr(s1_awaddr), .awlen(s1_awlen), .awburst(s1_awburst), .awsize(s1_awsize), .awvalid(s1_awvalid), .awready(s1_awready),
        .wdata(s1_wdata), .wstrb(s1_wstrb), .wlast(s1_wlast), .wvalid(s1_wvalid), .wready(s1_wready),
        .bid(s1_bid), .bresp(s1_bresp), .bvalid(s1_bvalid), .bready(s1_bready),
        .arid(s1_arid), .araddr(s1_araddr), .arlen(s1_arlen), .arburst(s1_arburst), .arsize(s1_arsize), .arvalid(s1_arvalid), .arready(s1_arready),
        .rid(s1_rid), .rdata(s1_rdata), .rresp(s1_rresp), .rlast(s1_rlast), .rvalid(s1_rvalid), .rready(s1_rready)
    );

    // --- Bus Monitor ---
    wire [31:0] total_reads;
    wire [31:0] total_writes;
    wire [31:0] avg_read_latency;
    wire [31:0] avg_write_latency;
    wire [31:0] error_count;
    wire       protocol_error;

    axi_bus_monitor #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .ID_WIDTH(ID_WIDTH)
    ) mon0 (
        .clk(clk), .rst_n(rst_n),
        // connect to master and slave channels as taps (we pass masters' signals & interconnect slave-side)
        // For simplicity we monitor master's AW/AR and the corresponding R/B responses from slaves
        .m0_awvalid(m0_awvalid), .m0_awready(m0_awready), .m0_awaddr(m0_awaddr),
        .m0_arvalid(m0_arvalid), .m0_arready(m0_arready), .m0_araddr(m0_araddr),
        .s0_rvalid(s0_rvalid), .s0_rready(s0_rready), .s0_rdata(s0_rdata),
        .s0_bvalid(s0_bvalid), .s0_bready(s0_bready),
        .total_reads(total_reads), .total_writes(total_writes),
        .avg_read_latency(avg_read_latency), .avg_write_latency(avg_write_latency),
        .error_count(error_count), .protocol_error(protocol_error)
    );

    // --- UART transmitter to stream metrics to host ---
    wire uart_busy;
    wire [7:0] uart_byte;
    wire uart_send;
    // Simple serializer: connect perf analyzer output to UART - instantiate small driver
    wire send_metrics;
    // We'll use a small perf analyzer to capture metrics registers (here mon0 outputs are used)
    // For demo we convert avg latencies to bytes and stream periodically

    perf_to_uart #(
        .DATA_WIDTH(DATA_WIDTH)
    ) p2u (
        .clk(clk), .rst_n(rst_n),
        .total_reads(total_reads),
        .total_writes(total_writes),
        .avg_read_latency(avg_read_latency),
        .avg_write_latency(avg_write_latency),
        .error_count(error_count),
        .uart_tx(uart_tx)
    );

    // --- LED status ---
    led_status led_drv (
        .clk(clk), .rst_n(rst_n),
        .protocol_error(protocol_error),
        .activity((total_reads != 0) | (total_writes != 0)),
        .leds(leds)
    );

endmodule*/

/*`timescale 1ns/1ps
module top_axi_soc #(
    parameter DATA_WIDTH = 64,      // 64-bit or 128-bit
    parameter ADDR_WIDTH = 32,
    parameter ID_WIDTH   = 4,
    parameter LEN_WIDTH  = 8,       // AXI4 AWLEN/ARLEN
    parameter NUM_MASTERS = 2,
    parameter NUM_SLAVES  = 2
)(
    input  wire clk,
    input  wire rst_n,
    output wire uart_tx,
    output wire [3:0] leds
);

    // -------------------------------
    // Master 0 signals
    // -------------------------------
    wire [ID_WIDTH-1:0] m0_awid;
    wire [ADDR_WIDTH-1:0] m0_awaddr;
    wire [LEN_WIDTH-1:0] m0_awlen;
    wire [1:0] m0_awburst;
    wire [2:0] m0_awsize;
    wire       m0_awvalid;
    wire       m0_awready;

    wire [DATA_WIDTH-1:0] m0_wdata;
    wire [DATA_WIDTH/8-1:0] m0_wstrb;
    wire       m0_wlast;
    wire       m0_wvalid;
    wire       m0_wready;

    wire [ID_WIDTH-1:0] m0_bid;
    wire [1:0] m0_bresp;
    wire       m0_bvalid;
    wire       m0_bready;

    wire [ID_WIDTH-1:0] m0_arid;
    wire [ADDR_WIDTH-1:0] m0_araddr;
    wire [LEN_WIDTH-1:0] m0_arlen;
    wire [1:0] m0_arburst;
    wire [2:0] m0_arsize;
    wire       m0_arvalid;
    wire       m0_arready;

    wire [ID_WIDTH-1:0] m0_rid;
    wire [DATA_WIDTH-1:0] m0_rdata;
    wire [1:0] m0_rresp;
    wire       m0_rlast;
    wire       m0_rvalid;
    wire       m0_rready;

    // -------------------------------
    // Master 1 signals
    // -------------------------------
    wire [ID_WIDTH-1:0] m1_awid;
    wire [ADDR_WIDTH-1:0] m1_awaddr;
    wire [LEN_WIDTH-1:0] m1_awlen;
    wire [1:0] m1_awburst;
    wire [2:0] m1_awsize;
    wire       m1_awvalid;
    wire       m1_awready;

    wire [DATA_WIDTH-1:0] m1_wdata;
    wire [DATA_WIDTH/8-1:0] m1_wstrb;
    wire       m1_wlast;
    wire       m1_wvalid;
    wire       m1_wready;

    wire [ID_WIDTH-1:0] m1_bid;
    wire [1:0] m1_bresp;
    wire       m1_bvalid;
    wire       m1_bready;

    wire [ID_WIDTH-1:0] m1_arid;
    wire [ADDR_WIDTH-1:0] m1_araddr;
    wire [LEN_WIDTH-1:0] m1_arlen;
    wire [1:0] m1_arburst;
    wire [2:0] m1_arsize;
    wire       m1_arvalid;
    wire       m1_arready;

    wire [ID_WIDTH-1:0] m1_rid;
    wire [DATA_WIDTH-1:0] m1_rdata;
    wire [1:0] m1_rresp;
    wire       m1_rlast;
    wire       m1_rvalid;
    wire       m1_rready;

    // -------------------------------
    // Slave 0 (Memory) signals
    // -------------------------------
    wire [ID_WIDTH-1:0] s0_awid;
    wire [ADDR_WIDTH-1:0] s0_awaddr;
    wire [LEN_WIDTH-1:0] s0_awlen;
    wire [1:0] s0_awburst;
    wire [2:0] s0_awsize;
    wire       s0_awvalid;
    wire       s0_awready;

    wire [DATA_WIDTH-1:0] s0_wdata;
    wire [DATA_WIDTH/8-1:0] s0_wstrb;
    wire       s0_wlast;
    wire       s0_wvalid;
    wire       s0_wready;

    wire [ID_WIDTH-1:0] s0_bid;
    wire [1:0] s0_bresp;
    wire       s0_bvalid;
    wire       s0_bready;

    wire [ID_WIDTH-1:0] s0_arid;
    wire [ADDR_WIDTH-1:0] s0_araddr;
    wire [LEN_WIDTH-1:0] s0_arlen;
    wire [1:0] s0_arburst;
    wire [2:0] s0_arsize;
    wire       s0_arvalid;
    wire       s0_arready;

    wire [ID_WIDTH-1:0] s0_rid;
    wire [DATA_WIDTH-1:0] s0_rdata;
    wire [1:0] s0_rresp;
    wire       s0_rlast;
    wire       s0_rvalid;
    wire       s0_rready;

    // -------------------------------
    // Slave 1 (Peripheral) signals
    // -------------------------------
    wire [ID_WIDTH-1:0] s1_awid;
    wire [ADDR_WIDTH-1:0] s1_awaddr;
    wire [LEN_WIDTH-1:0] s1_awlen;
    wire [1:0] s1_awburst;
    wire [2:0] s1_awsize;
    wire       s1_awvalid;
    wire       s1_awready;

    wire [DATA_WIDTH-1:0] s1_wdata;
    wire [DATA_WIDTH/8-1:0] s1_wstrb;
    wire       s1_wlast;
    wire       s1_wvalid;
    wire       s1_wready;

    wire [ID_WIDTH-1:0] s1_bid;
    wire [1:0] s1_bresp;
    wire       s1_bvalid;
    wire       s1_bready;

    wire [ID_WIDTH-1:0] s1_arid;
    wire [ADDR_WIDTH-1:0] s1_araddr;
    wire [LEN_WIDTH-1:0] s1_arlen;
    wire [1:0] s1_arburst;
    wire [2:0] s1_arsize;
    wire       s1_arvalid;
    wire       s1_arready;

    wire [ID_WIDTH-1:0] s1_rid;
    wire [DATA_WIDTH-1:0] s1_rdata;
    wire [1:0] s1_rresp;
    wire       s1_rlast;
    wire       s1_rvalid;
    wire       s1_rready;

    // -------------------------------
    // Instantiate 2 Masters
    // -------------------------------
    axi_master_tbgen #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .ID_WIDTH(ID_WIDTH),
        .LEN_WIDTH(LEN_WIDTH)
    ) master0 (
        .clk(clk), .rst_n(rst_n),
        .awid(m0_awid), .awaddr(m0_awaddr), .awlen(m0_awlen), .awburst(m0_awburst), .awsize(m0_awsize),
        .awvalid(m0_awvalid), .awready(m0_awready),
        .wdata(m0_wdata), .wstrb(m0_wstrb), .wlast(m0_wlast), .wvalid(m0_wvalid), .wready(m0_wready),
        .bid(m0_bid), .bresp(m0_bresp), .bvalid(m0_bvalid), .bready(m0_bready),
        .arid(m0_arid), .araddr(m0_araddr), .arlen(m0_arlen), .arburst(m0_arburst), .arsize(m0_arsize),
        .arvalid(m0_arvalid), .arready(m0_arready),
        .rid(m0_rid), .rdata(m0_rdata), .rresp(m0_rresp), .rlast(m0_rlast), .rvalid(m0_rvalid), .rready(m0_rready),
        .master_id(0)
    );

    axi_master_tbgen #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .ID_WIDTH(ID_WIDTH),
        .LEN_WIDTH(LEN_WIDTH)
    ) master1 (
        .clk(clk), .rst_n(rst_n),
        .awid(m1_awid), .awaddr(m1_awaddr), .awlen(m1_awlen), .awburst(m1_awburst), .awsize(m1_awsize),
        .awvalid(m1_awvalid), .awready(m1_awready),
        .wdata(m1_wdata), .wstrb(m1_wstrb), .wlast(m1_wlast), .wvalid(m1_wvalid), .wready(m1_wready),
        .bid(m1_bid), .bresp(m1_bresp), .bvalid(m1_bvalid), .bready(m1_bready),
        .arid(m1_arid), .araddr(m1_araddr), .arlen(m1_arlen), .arburst(m1_arburst), .arsize(m1_arsize),
        .arvalid(m1_arvalid), .arready(m1_arready),
        .rid(m1_rid), .rdata(m1_rdata), .rresp(m1_rresp), .rlast(m1_rlast), .rvalid(m1_rvalid), .rready(m1_rready),
        .master_id(1)
    );

    // -------------------------------
    // Instantiate AXI Interconnect
    // -------------------------------
    axi_interconnect #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .ID_WIDTH(ID_WIDTH),
        .LEN_WIDTH(LEN_WIDTH)
    ) intercon (
        .clk(clk), .rst_n(rst_n),
        // Master 0 ports
        .m_awid_0(m0_awid), .m_awaddr_0(m0_awaddr), .m_awlen_0(m0_awlen), .m_awburst_0(m0_awburst), .m_awsize_0(m0_awsize), .m_awvalid_0(m0_awvalid), .m_awready_0(m0_awready),
        .m_wdata_0(m0_wdata), .m_wstrb_0(m0_wstrb), .m_wlast_0(m0_wlast), .m_wvalid_0(m0_wvalid), .m_wready_0(m0_wready),
        .m_bid_0(m0_bid), .m_bresp_0(m0_bresp), .m_bvalid_0(m0_bvalid), .m_bready_0(m0_bready),
        .m_arid_0(m0_arid), .m_araddr_0(m0_araddr), .m_arlen_0(m0_arlen), .m_arburst_0(m0_arburst), .m_arsize_0(m0_arsize), .m_arvalid_0(m0_arvalid), .m_arready_0(m0_arready),
        .m_rid_0(m0_rid), .m_rdata_0(m0_rdata), .m_rresp_0(m0_rresp), .m_rlast_0(m0_rlast), .m_rvalid_0(m0_rvalid), .m_rready_0(m0_rready),
        // Master 1 ports
        .m_awid_1(m1_awid), .m_awaddr_1(m1_awaddr), .m_awlen_1(m1_awlen), .m_awburst_1(m1_awburst), .m_awsize_1(m1_awsize), .m_awvalid_1(m1_awvalid), .m_awready_1(m1_awready),
        .m_wdata_1(m1_wdata), .m_wstrb_1(m1_wstrb), .m_wlast_1(m1_wlast), .m_wvalid_1(m1_wvalid), .m_wready_1(m1_wready),
        .m_bid_1(m1_bid), .m_bresp_1(m1_bresp), .m_bvalid_1(m1_bvalid), .m_bready_1(m1_bready),
        .m_arid_1(m1_arid), .m_araddr_1(m1_araddr), .m_arlen_1(m1_arlen), .m_arburst_1(m1_arburst), .m_arsize_1(m1_arsize), .m_arvalid_1(m1_arvalid), .m_arready_1(m1_arready),
        .m_rid_1(m1_rid), .m_rdata_1(m1_rdata), .m_rresp_1(m1_rresp), .m_rlast_1(m1_rlast), .m_rvalid_1(m1_rvalid), .m_rready_1(m1_rready),
        // Slave 0
        .s_awid_0(s0_awid), .s_awaddr_0(s0_awaddr), .s_awlen_0(s0_awlen), .s_awburst_0(s0_awburst), .s_awsize_0(s0_awsize), .s_awvalid_0(s0_awvalid), .s_awready_0(s0_awready),
        .s_wdata_0(s0_wdata), .s_wstrb_0(s0_wstrb), .s_wlast_0(s0_wlast), .s_wvalid_0(s0_wvalid), .s_wready_0(s0_wready),
        .s_bid_0(s0_bid), .s_bresp_0(s0_bresp), .s_bvalid_0(s0_bvalid), .s_bready_0(s0_bready),
        .s_arid_0(s0_arid), .s_araddr_0(s0_araddr), .s_arlen_0(s0_arlen), .s_arburst_0(s0_arburst), .s_arsize_0(s0_arsize), .s_arvalid_0(s0_arvalid), .s_arready_0(s0_arready),
        .s_rid_0(s0_rid), .s_rdata_0(s0_rdata), .s_rresp_0(s0_rresp), .s_rlast_0(s0_rlast), .s_rvalid_0(s0_rvalid), .s_rready_0(s0_rready),
        // Slave 1
        .s_awid_1(s1_awid), .s_awaddr_1(s1_awaddr), .s_awlen_1(s1_awlen), .s_awburst_1(s1_awburst), .s_awsize_1(s1_awsize), .s_awvalid_1(s1_awvalid), .s_awready_1(s1_awready),
        .s_wdata_1(s1_wdata), .s_wstrb_1(s1_wstrb), .s_wlast_1(s1_wlast), .s_wvalid_1(s1_wvalid), .s_wready_1(s1_wready),
        .s_bid_1(s1_bid), .s_bresp_1(s1_bresp), .s_bvalid_1(s1_bvalid), .s_bready_1(s1_bready),
        .s_arid_1(s1_arid), .s_araddr_1(s1_araddr), .s_arlen_1(s1_arlen), .s_arburst_1(s1_arburst), .s_arsize_1(s1_arsize), .s_arvalid_1(s1_arvalid), .s_arready_1(s1_arready),
        .s_rid_1(s1_rid), .s_rdata_1(s1_rdata), .s_rresp_1(s1_rresp), .s_rlast_1(s1_rlast), .s_rvalid_1(s1_rvalid), .s_rready_1(s1_rready)
    );

    // -------------------------------
    // Instantiate Slave Memories
    // -------------------------------
    axi_slave_mem #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .ID_WIDTH(ID_WIDTH),
        .MEM_DEPTH(1024)
    ) sram0 (
        .clk(clk), .rst_n(rst_n),
        .awid(s0_awid), .awaddr(s0_awaddr), .awlen(s0_awlen), .awburst(s0_awburst), .awsize(s0_awsize),
        .awvalid(s0_awvalid), .awready(s0_awready),
        .wdata(s0_wdata), .wstrb(s0_wstrb), .wlast(s0_wlast), .wvalid(s0_wvalid), .wready(s0_wready),
        .bid(s0_bid), .bresp(s0_bresp), .bvalid(s0_bvalid), .bready(s0_bready),
        .arid(s0_arid), .araddr(s0_araddr), .arlen(s0_arlen), .arburst(s0_arburst), .arsize(s0_arsize),
        .arvalid(s0_arvalid), .arready(s0_arready),
        .rid(s0_rid), .rdata(s0_rdata), .rresp(s0_rresp), .rlast(s0_rlast), .rvalid(s0_rvalid), .rready(s0_rready)
    );

    axi_slave_mem #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .ID_WIDTH(ID_WIDTH),
        .MEM_DEPTH(256)
    ) periph1 (
        .clk(clk), .rst_n(rst_n),
        .awid(s1_awid), .awaddr(s1_awaddr), .awlen(s1_awlen), .awburst(s1_awburst), .awsize(s1_awsize),
        .awvalid(s1_awvalid), .awready(s1_awready),
        .wdata(s1_wdata), .wstrb(s1_wstrb), .wlast(s1_wlast), .wvalid(s1_wvalid), .wready(s1_wready),
        .bid(s1_bid), .bresp(s1_bresp), .bvalid(s1_bvalid), .bready(s1_bready),
        .arid(s1_arid), .araddr(s1_araddr), .arlen(s1_arlen), .arburst(s1_arburst), .arsize(s1_arsize),
        .arvalid(s1_arvalid), .arready(s1_arready),
        .rid(s1_rid), .rdata(s1_rdata), .rresp(s1_rresp), .rlast(s1_rlast), .rvalid(s1_rvalid), .rready(s1_rready)
    );

    // -------------------------------
    // Bus Monitor for Master 0
    // -------------------------------
    wire [31:0] total_reads;
    wire [31:0] total_writes;
    wire [31:0] avg_read_latency;
    wire [31:0] avg_write_latency;
    wire [31:0] error_count;
    wire        protocol_error;

    axi_bus_monitor #(
        .DATA_WIDTH(DATA_WIDTH),
        .ID_WIDTH(ID_WIDTH)
    ) mon0 (
        .clk(clk),
        .rst_n(rst_n),
        // Master write
        .m_awid(m0_awid), .m_awvalid(m0_awvalid), .m_awready(m0_awready),
        .m_wdata(m0_wdata), .m_wvalid(m0_wvalid), .m_wready(m0_wready),
        // Master read
        .m_arid(m0_arid), .m_arvalid(m0_arvalid), .m_arready(m0_arready),
        .m_rdata(s0_rdata), .m_rvalid(s0_rvalid), .m_rready(s0_rready),
        // Outputs
        .total_reads(total_reads),
        .total_writes(total_writes),
        .avg_read_latency(avg_read_latency),
        .avg_write_latency(avg_write_latency),
        .error_count(error_count),
        .protocol_error(protocol_error)
    );

    // -------------------------------
    // UART & LED drivers
    // -------------------------------
    perf_to_uart #(
        .DATA_WIDTH(DATA_WIDTH)
    ) p2u (
        .clk(clk), .rst_n(rst_n),
        .total_reads(total_reads),
        .total_writes(total_writes),
        .avg_read_latency(avg_read_latency),
        .avg_write_latency(avg_write_latency),
        .error_count(error_count),
        .uart_tx(uart_tx)
    );

    led_status led_drv (
        .clk(clk), .rst_n(rst_n),
        .protocol_error(protocol_error),
        .activity((total_reads != 0) | (total_writes != 0)),
        .leds(leds)
    );

endmodule*/


`timescale 1ns/1ps
module top_axi_soc #(
    parameter DATA_WIDTH = 64,
    parameter ADDR_WIDTH = 32,
    parameter ID_WIDTH   = 4,
    parameter LEN_WIDTH  = 8,  // AWLEN/ARLEN width (AXI4: 8)
    parameter NUM_MASTERS = 2,
    parameter NUM_SLAVES  = 2
)(
    input  wire clk,
    input  wire rst_n,
    output wire uart_tx,
    output wire [3:0] leds
);

    // ------------------------------
    // Master 0 AXI signals
    // ------------------------------
    wire [ID_WIDTH-1:0] m0_awid;
    wire [ADDR_WIDTH-1:0] m0_awaddr;
    wire [LEN_WIDTH-1:0] m0_awlen;
    wire [1:0] m0_awburst;
    wire [2:0] m0_awsize;
    wire       m0_awvalid;
    wire       m0_awready;

    wire [DATA_WIDTH-1:0] m0_wdata;
    wire [DATA_WIDTH/8-1:0] m0_wstrb;
    wire       m0_wlast;
    wire       m0_wvalid;
    wire       m0_wready;

    wire [ID_WIDTH-1:0] m0_bid;
    wire [1:0] m0_bresp;
    wire       m0_bvalid;
    wire       m0_bready;

    wire [ID_WIDTH-1:0] m0_arid;
    wire [ADDR_WIDTH-1:0] m0_araddr;
    wire [LEN_WIDTH-1:0] m0_arlen;
    wire [1:0] m0_arburst;
    wire [2:0] m0_arsize;
    wire       m0_arvalid;
    wire       m0_arready;

    wire [ID_WIDTH-1:0] m0_rid;
    wire [DATA_WIDTH-1:0] m0_rdata;
    wire [1:0] m0_rresp;
    wire       m0_rlast;
    wire       m0_rvalid;
    wire       m0_rready;

    // ------------------------------
    // Master 1 AXI signals (same as above)
    // ------------------------------
    wire [ID_WIDTH-1:0] m1_awid;
    wire [ADDR_WIDTH-1:0] m1_awaddr;
    wire [LEN_WIDTH-1:0] m1_awlen;
    wire [1:0] m1_awburst;
    wire [2:0] m1_awsize;
    wire       m1_awvalid;
    wire       m1_awready;

    wire [DATA_WIDTH-1:0] m1_wdata;
    wire [DATA_WIDTH/8-1:0] m1_wstrb;
    wire       m1_wlast;
    wire       m1_wvalid;
    wire       m1_wready;

    wire [ID_WIDTH-1:0] m1_bid;
    wire [1:0] m1_bresp;
    wire       m1_bvalid;
    wire       m1_bready;

    wire [ID_WIDTH-1:0] m1_arid;
    wire [ADDR_WIDTH-1:0] m1_araddr;
    wire [LEN_WIDTH-1:0] m1_arlen;
    wire [1:0] m1_arburst;
    wire [2:0] m1_arsize;
    wire       m1_arvalid;
    wire       m1_arready;

    wire [ID_WIDTH-1:0] m1_rid;
    wire [DATA_WIDTH-1:0] m1_rdata;
    wire [1:0] m1_rresp;
    wire       m1_rlast;
    wire       m1_rvalid;
    wire       m1_rready;

    // ------------------------------
    // Slave 0 (memory)
    // ------------------------------
    wire [ID_WIDTH-1:0] s0_awid;
    wire [ADDR_WIDTH-1:0] s0_awaddr;
    wire [LEN_WIDTH-1:0] s0_awlen;
    wire [1:0] s0_awburst;
    wire [2:0] s0_awsize;
    wire       s0_awvalid;
    wire       s0_awready;

    wire [DATA_WIDTH-1:0] s0_wdata;
    wire [DATA_WIDTH/8-1:0] s0_wstrb;
    wire       s0_wlast;
    wire       s0_wvalid;
    wire       s0_wready;

    wire [ID_WIDTH-1:0] s0_bid;
    wire [1:0] s0_bresp;
    wire       s0_bvalid;
    wire       s0_bready;

    wire [ID_WIDTH-1:0] s0_arid;
    wire [ADDR_WIDTH-1:0] s0_araddr;
    wire [LEN_WIDTH-1:0] s0_arlen;
    wire [1:0] s0_arburst;
    wire [2:0] s0_arsize;
    wire       s0_arvalid;
    wire       s0_arready;

    wire [ID_WIDTH-1:0] s0_rid;
    wire [DATA_WIDTH-1:0] s0_rdata;
    wire [1:0] s0_rresp;
    wire       s0_rlast;
    wire       s0_rvalid;
    wire       s0_rready;

    // ------------------------------
    // Slave 1 (peripheral)
    // ------------------------------
    wire [ID_WIDTH-1:0] s1_awid;
    wire [ADDR_WIDTH-1:0] s1_awaddr;
    wire [LEN_WIDTH-1:0] s1_awlen;
    wire [1:0] s1_awburst;
    wire [2:0] s1_awsize;
    wire       s1_awvalid;
    wire       s1_awready;

    wire [DATA_WIDTH-1:0] s1_wdata;
    wire [DATA_WIDTH/8-1:0] s1_wstrb;
    wire       s1_wlast;
    wire       s1_wvalid;
    wire       s1_wready;

    wire [ID_WIDTH-1:0] s1_bid;
    wire [1:0] s1_bresp;
    wire       s1_bvalid;
    wire       s1_bready;

    wire [ID_WIDTH-1:0] s1_arid;
    wire [ADDR_WIDTH-1:0] s1_araddr;
    wire [LEN_WIDTH-1:0] s1_arlen;
    wire [1:0] s1_arburst;
    wire [2:0] s1_arsize;
    wire       s1_arvalid;
    wire       s1_arready;

    wire [ID_WIDTH-1:0] s1_rid;
    wire [DATA_WIDTH-1:0] s1_rdata;
    wire [1:0] s1_rresp;
    wire       s1_rlast;
    wire       s1_rvalid;
    wire       s1_rready;

    // ------------------------------
    // Instantiate Master Stimulus (for simulation)
    // ------------------------------
    axi_master_tbgen #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .ID_WIDTH(ID_WIDTH),
        .LEN_WIDTH(LEN_WIDTH)
    ) master0 (
        .clk(clk), .rst_n(rst_n),
        .awid(m0_awid), .awaddr(m0_awaddr), .awlen(m0_awlen),
        .awburst(m0_awburst), .awsize(m0_awsize), .awvalid(m0_awvalid), .awready(m0_awready),
        .wdata(m0_wdata), .wstrb(m0_wstrb), .wlast(m0_wlast), .wvalid(m0_wvalid), .wready(m0_wready),
        .bid(m0_bid), .bresp(m0_bresp), .bvalid(m0_bvalid), .bready(m0_bready),
        .arid(m0_arid), .araddr(m0_araddr), .arlen(m0_arlen),
        .arburst(m0_arburst), .arsize(m0_arsize), .arvalid(m0_arvalid), .arready(m0_arready),
        .rid(m0_rid), .rdata(m0_rdata), .rresp(m0_rresp), .rlast(m0_rlast), .rvalid(m0_rvalid), .rready(m0_rready),
        .master_id(0)
    );

    axi_master_tbgen #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .ID_WIDTH(ID_WIDTH),
        .LEN_WIDTH(LEN_WIDTH)
    ) master1 (
        .clk(clk), .rst_n(rst_n),
        .awid(m1_awid), .awaddr(m1_awaddr), .awlen(m1_awlen),
        .awburst(m1_awburst), .awsize(m1_awsize), .awvalid(m1_awvalid), .awready(m1_awready),
        .wdata(m1_wdata), .wstrb(m1_wstrb), .wlast(m1_wlast), .wvalid(m1_wvalid), .wready(m1_wready),
        .bid(m1_bid), .bresp(m1_bresp), .bvalid(m1_bvalid), .bready(m1_bready),
        .arid(m1_arid), .araddr(m1_araddr), .arlen(m1_arlen),
        .arburst(m1_arburst), .arsize(m1_arsize), .arvalid(m1_arvalid), .arready(m1_arready),
        .rid(m1_rid), .rdata(m1_rdata), .rresp(m1_rresp), .rlast(m1_rlast), .rvalid(m1_rvalid), .rready(m1_rready),
        .master_id(1)
    );

    // ------------------------------
    // AXI Interconnect
    // ------------------------------
    axi_interconnect #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .ID_WIDTH(ID_WIDTH),
        .LEN_WIDTH(LEN_WIDTH)
    ) intercon (
        .clk(clk), .rst_n(rst_n),
        .m_awid_0(m0_awid), .m_awaddr_0(m0_awaddr), .m_awlen_0(m0_awlen), .m_awburst_0(m0_awburst), .m_awsize_0(m0_awsize), .m_awvalid_0(m0_awvalid), .m_awready_0(m0_awready),
        .m_wdata_0(m0_wdata), .m_wstrb_0(m0_wstrb), .m_wlast_0(m0_wlast), .m_wvalid_0(m0_wvalid), .m_wready_0(m0_wready),
        .m_bid_0(m0_bid), .m_bresp_0(m0_bresp), .m_bvalid_0(m0_bvalid), .m_bready_0(m0_bready),
        .m_arid_0(m0_arid), .m_araddr_0(m0_araddr), .m_arlen_0(m0_arlen), .m_arburst_0(m0_arburst), .m_arsize_0(m0_arsize), .m_arvalid_0(m0_arvalid), .m_arready_0(m0_arready),
        .m_rid_0(m0_rid), .m_rdata_0(m0_rdata), .m_rresp_0(m0_rresp), .m_rlast_0(m0_rlast), .m_rvalid_0(m0_rvalid), .m_rready_0(m0_rready),

        .m_awid_1(m1_awid), .m_awaddr_1(m1_awaddr), .m_awlen_1(m1_awlen), .m_awburst_1(m1_awburst), .m_awsize_1(m1_awsize), .m_awvalid_1(m1_awvalid), .m_awready_1(m1_awready),
        .m_wdata_1(m1_wdata), .m_wstrb_1(m1_wstrb), .m_wlast_1(m1_wlast), .m_wvalid_1(m1_wvalid), .m_wready_1(m1_wready),
        .m_bid_1(m1_bid), .m_bresp_1(m1_bresp), .m_bvalid_1(m1_bvalid), .m_bready_1(m1_bready),
        .m_arid_1(m1_arid), .m_araddr_1(m1_araddr), .m_arlen_1(m1_arlen), .m_arburst_1(m1_arburst), .m_arsize_1(m1_arsize), .m_arvalid_1(m1_arvalid), .m_arready_1(m1_arready),
        .m_rid_1(m1_rid), .m_rdata_1(m1_rdata), .m_rresp_1(m1_rresp), .m_rlast_1(m1_rlast), .m_rvalid_1(m1_rvalid), .m_rready_1(m1_rready),

        .s_awid_0(s0_awid), .s_awaddr_0(s0_awaddr), .s_awlen_0(s0_awlen), .s_awburst_0(s0_awburst), .s_awsize_0(s0_awsize), .s_awvalid_0(s0_awvalid), .s_awready_0(s0_awready),
        .s_wdata_0(s0_wdata), .s_wstrb_0(s0_wstrb), .s_wlast_0(s0_wlast), .s_wvalid_0(s0_wvalid), .s_wready_0(s0_wready),
        .s_bid_0(s0_bid), .s_bresp_0(s0_bresp), .s_bvalid_0(s0_bvalid), .s_bready_0(s0_bready),
        .s_arid_0(s0_arid), .s_araddr_0(s0_araddr), .s_arlen_0(s0_arlen), .s_arburst_0(s0_arburst), .s_arsize_0(s0_arsize), .s_arvalid_0(s0_arvalid), .s_arready_0(s0_arready),
        .s_rid_0(s0_rid), .s_rdata_0(s0_rdata), .s_rresp_0(s0_rresp), .s_rlast_0(s0_rlast), .s_rvalid_0(s0_rvalid), .s_rready_0(s0_rready),

        .s_awid_1(s1_awid), .s_awaddr_1(s1_awaddr), .s_awlen_1(s1_awlen), .s_awburst_1(s1_awburst), .s_awsize_1(s1_awsize), .s_awvalid_1(s1_awvalid), .s_awready_1(s1_awready),
        .s_wdata_1(s1_wdata), .s_wstrb_1(s1_wstrb), .s_wlast_1(s1_wlast), .s_wvalid_1(s1_wvalid), .s_wready_1(s1_wready),
        .s_bid_1(s1_bid), .s_bresp_1(s1_bresp), .s_bvalid_1(s1_bvalid), .s_bready_1(s1_bready),
        .s_arid_1(s1_arid), .s_araddr_1(s1_araddr), .s_arlen_1(s1_arlen), .s_arburst_1(s1_arburst), .s_arsize_1(s1_arsize), .s_arvalid_1(s1_arvalid), .s_arready_1(s1_arready),
        .s_rid_1(s1_rid), .s_rdata_1(s1_rdata), .s_rresp_1(s1_rresp), .s_rlast_1(s1_rlast), .s_rvalid_1(s1_rvalid), .s_rready_1(s1_rready)
    );

    // ------------------------------
    // AXI Slave memories
    // ------------------------------
    axi_slave_mem #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .ID_WIDTH(ID_WIDTH),
        .MEM_DEPTH(1024)
    ) sram0 (
        .clk(clk), .rst_n(rst_n),
        .awid(s0_awid), .awaddr(s0_awaddr), .awlen(s0_awlen), .awburst(s0_awburst), .awsize(s0_awsize), .awvalid(s0_awvalid), .awready(s0_awready),
        .wdata(s0_wdata), .wstrb(s0_wstrb), .wlast(s0_wlast), .wvalid(s0_wvalid), .wready(s0_wready),
        .bid(s0_bid), .bresp(s0_bresp), .bvalid(s0_bvalid), .bready(s0_bready),
        .arid(s0_arid), .araddr(s0_araddr), .arlen(s0_arlen), .arburst(s0_arburst), .arsize(s0_arsize), .arvalid(s0_arvalid), .arready(s0_arready),
        .rid(s0_rid), .rdata(s0_rdata), .rresp(s0_rresp), .rlast(s0_rlast), .rvalid(s0_rvalid), .rready(s0_rready)
    );

    axi_slave_mem #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .ID_WIDTH(ID_WIDTH),
        .MEM_DEPTH(256)
    ) periph1 (
        .clk(clk), .rst_n(rst_n),
        .awid(s1_awid), .awaddr(s1_awaddr), .awlen(s1_awlen), .awburst(s1_awburst), .awsize(s1_awsize), .awvalid(s1_awvalid), .awready(s1_awready),
        .wdata(s1_wdata), .wstrb(s1_wstrb), .wlast(s1_wlast), .wvalid(s1_wvalid), .wready(s1_wready),
        .bid(s1_bid), .bresp(s1_bresp), .bvalid(s1_bvalid), .bready(s1_bready),
        .arid(s1_arid), .araddr(s1_araddr), .arlen(s1_arlen), .arburst(s1_arburst), .arsize(s1_arsize), .arvalid(s1_arvalid), .arready(s1_arready),
        .rid(s1_rid), .rdata(s1_rdata), .rresp(s1_rresp), .rlast(s1_rlast), .rvalid(s1_rvalid), .rready(s1_rready)
    );

    // ------------------------------
    // Updated Bus Monitor (tracks both masters)
    // ------------------------------
    wire [31:0] total_reads, total_writes, avg_read_latency, avg_write_latency, error_count;
    wire        protocol_error;

    axi_bus_monitor #(
        .DATA_WIDTH(DATA_WIDTH),
        .ID_WIDTH(ID_WIDTH)
    ) mon0 (
        .clk(clk), .rst_n(rst_n),
        .m_awid({m0_awid, m1_awid}),
        .m_awvalid({m0_awvalid, m1_awvalid}),
        .m_awready({m0_awready, m1_awready}),
        .m_wdata({m0_wdata, m1_wdata}),
        .m_wvalid({m0_wvalid, m1_wvalid}),
        .m_wready({m0_wready, m1_wready}),
        .m_arid({m0_arid, m1_arid}),
        .m_arvalid({m0_arvalid, m1_arvalid}),
        .m_arready({m0_arready, m1_arready}),
        .m_rdata({m0_rdata, m1_rdata}),
        .m_rvalid({m0_rvalid, m1_rvalid}),
        .m_rready({m0_rready, m1_rready}),
        .s_bvalid({s0_bvalid, s1_bvalid}),
        .s_bready({s0_bready, s1_bready}),
        .s_rvalid({s0_rvalid, s1_rvalid}),
        .s_rready({s0_rready, s1_rready}),
        .total_reads(total_reads),
        .total_writes(total_writes),
        .avg_read_latency(avg_read_latency),
        .avg_write_latency(avg_write_latency),
        .error_count(error_count),
        .protocol_error(protocol_error)
    );

    // ------------------------------
    // UART output for performance metrics
    // ------------------------------
    perf_to_uart #(
        .DATA_WIDTH(DATA_WIDTH)
    ) p2u (
        .clk(clk), .rst_n(rst_n),
        .total_reads(total_reads),
        .total_writes(total_writes),
        .avg_read_latency(avg_read_latency),
        .avg_write_latency(avg_write_latency),
        .error_count(error_count),
        .uart_tx(uart_tx)
    );

    // ------------------------------
    // LED driver
    // ------------------------------
    led_status led_drv (
        .clk(clk), .rst_n(rst_n),
        .protocol_error(protocol_error),
        .activity((total_reads != 0) | (total_writes != 0)),
        .leds(leds)
    );

endmodule

