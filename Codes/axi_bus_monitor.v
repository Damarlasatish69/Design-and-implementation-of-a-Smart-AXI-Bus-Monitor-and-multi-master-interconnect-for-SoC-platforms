/*`timescale 1ns/1ps
module axi_bus_monitor #(
    parameter DATA_WIDTH = 64,
    parameter ADDR_WIDTH = 32,
    parameter ID_WIDTH   = 4
)(
    input  wire clk,
    input  wire rst_n,
    input  wire m0_awvalid,
    input  wire m0_awready,
    input  wire [ADDR_WIDTH-1:0] m0_awaddr,
    input  wire m0_arvalid,
    input  wire m0_arready,
    input  wire [ADDR_WIDTH-1:0] m0_araddr,
    input  wire s0_rvalid,
    input  wire s0_rready,
    input  wire [DATA_WIDTH-1:0] s0_rdata,
    input  wire s0_bvalid,
    input  wire s0_bready,
    output reg [31:0] total_reads,
    output reg [31:0] total_writes,
    output reg [31:0] avg_read_latency,
    output reg [31:0] avg_write_latency,
    output reg [31:0] error_count,
    output reg protocol_error
);
    reg [31:0] read_lat_acc, write_lat_acc;

    always @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            total_reads <= 0; total_writes <= 0;
            read_lat_acc <= 0; write_lat_acc <= 0;
            avg_read_latency <= 0; avg_write_latency <= 0;
            error_count <= 0; protocol_error <= 0;
        end else begin
            if(m0_awvalid && m0_awready) total_writes <= total_writes +1;
            if(m0_arvalid && m0_arready) total_reads  <= total_reads  +1;

            if(s0_rvalid && s0_rready) begin
                read_lat_acc <= read_lat_acc +1;
                avg_read_latency <= read_lat_acc / (total_reads==0?1:total_reads);
            end
            if(s0_bvalid && s0_bready) begin
                write_lat_acc <= write_lat_acc +1;
                avg_write_latency <= write_lat_acc / (total_writes==0?1:total_writes);
            end

            // Simple protocol error check
            if((m0_awvalid && !m0_awready) || (m0_arvalid && !m0_arready))
                protocol_error <= 0;
            else
                protocol_error <= protocol_error; // persist
        end
    end
endmodule*/

`timescale 1ns/1ps
module axi_bus_monitor #(
    parameter DATA_WIDTH = 64,
    parameter ID_WIDTH   = 4,
    parameter NUM_MASTERS = 2
)(
    input  wire clk,
    input  wire rst_n,

    // Master AXI inputs (concatenated)
    input  wire [NUM_MASTERS*ID_WIDTH-1:0] m_awid,
    input  wire [NUM_MASTERS-1:0]          m_awvalid,
    input  wire [NUM_MASTERS-1:0]          m_awready,

    input  wire [NUM_MASTERS*DATA_WIDTH-1:0] m_wdata,
    input  wire [NUM_MASTERS-1:0]           m_wvalid,
    input  wire [NUM_MASTERS-1:0]           m_wready,

    input  wire [NUM_MASTERS*ID_WIDTH-1:0] m_arid,
    input  wire [NUM_MASTERS-1:0]          m_arvalid,
    input  wire [NUM_MASTERS-1:0]          m_arready,

    input  wire [NUM_MASTERS*DATA_WIDTH-1:0] m_rdata,
    input  wire [NUM_MASTERS-1:0]           m_rvalid,
    input  wire [NUM_MASTERS-1:0]           m_rready,

    // Slave responses
    input  wire [NUM_MASTERS-1:0] s_bvalid,
    input  wire [NUM_MASTERS-1:0] s_bready,
    input  wire [NUM_MASTERS-1:0] s_rvalid,
    input  wire [NUM_MASTERS-1:0] s_rready,

    // Outputs
    output reg [31:0] total_reads,
    output reg [31:0] total_writes,
    output reg [31:0] avg_read_latency,
    output reg [31:0] avg_write_latency,
    output reg [31:0] error_count,
    output reg        protocol_error
);

    // Internal counters per master
    integer i;
    reg [31:0] read_count [0:NUM_MASTERS-1];
    reg [31:0] write_count [0:NUM_MASTERS-1];
    reg [31:0] read_latency [0:NUM_MASTERS-1];
    reg [31:0] write_latency [0:NUM_MASTERS-1];

    // Simple protocol error check
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            total_reads       <= 0;
            total_writes      <= 0;
            avg_read_latency  <= 0;
            avg_write_latency <= 0;
            error_count       <= 0;
            protocol_error    <= 0;
            for (i=0; i<NUM_MASTERS; i=i+1) begin
                read_count[i]     <= 0;
                write_count[i]    <= 0;
                read_latency[i]   <= 0;
                write_latency[i]  <= 0;
            end
        end else begin
            total_reads  = 0;
            total_writes = 0;
            error_count  = 0;
            protocol_error = 0;
            avg_read_latency  = 0;
            avg_write_latency = 0;

            for (i=0; i<NUM_MASTERS; i=i+1) begin
                // Update write counts
                if (m_awvalid[i] & m_awready[i])
                    write_count[i] = write_count[i] + 1;
                if (m_wvalid[i] & m_wready[i])
                    write_latency[i] = write_latency[i] + 1; // simple cycle count

                // Update read counts
                if (m_arvalid[i] & m_arready[i])
                    read_count[i] = read_count[i] + 1;
                if (m_rvalid[i] & m_rready[i])
                    read_latency[i] = read_latency[i] + 1; // simple cycle count

                // protocol error if slave ready not matched
                if ((s_bvalid[i] & ~s_bready[i]) | (s_rvalid[i] & ~s_rready[i]))
                    protocol_error = 1;

                total_reads  = total_reads + read_count[i];
                total_writes = total_writes + write_count[i];
                error_count  = error_count + (protocol_error ? 1 : 0);
            end

            // average latencies
            if (total_reads != 0)
                avg_read_latency = (read_latency[0]+read_latency[1]) / total_reads;
            if (total_writes != 0)
                avg_write_latency = (write_latency[0]+write_latency[1]) / total_writes;
        end
    end

endmodule
