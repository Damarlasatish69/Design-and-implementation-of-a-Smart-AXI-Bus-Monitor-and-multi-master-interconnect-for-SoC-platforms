/*`timescale 1ns/1ps
module tb_top_axi_soc;
    reg clk, rst_n;
    wire uart_tx;
    wire [3:0] leds;

    top_axi_soc uut(
        .clk(clk),
        .rst_n(rst_n),
        .uart_tx(uart_tx),
        .leds(leds)
    );

    initial begin
        clk = 0; rst_n = 0;
        #50 rst_n = 1;
    end

    always #5 clk = ~clk; // 100MHz
endmodule*/


/*`timescale 1ns/1ps
module tb_top_axi_soc;

    // Clock / Reset
    reg clk;
    reg rst_n;

    // UART / LEDs (optional)
    wire uart_tx;
    wire [3:0] leds;

    // Instantiate DUT
    top_axi_soc #(
        .DATA_WIDTH(64),
        .ADDR_WIDTH(32),
        .ID_WIDTH(4),
        .LEN_WIDTH(8),
        .NUM_MASTERS(2),
        .NUM_SLAVES(2)
    ) uut (
        .clk(clk),
        .rst_n(rst_n),
        .uart_tx(uart_tx),
        .leds(leds)
    );

    // Clock generation: 10ns period -> 100MHz
    initial clk = 0;
    always #5 clk = ~clk;

    // Reset sequence
    initial begin
        rst_n = 0;
        #20 rst_n = 1;
    end

    // Monitor outputs
    reg [31:0] last_reads, last_writes;
    initial begin
        last_reads = 0;
        last_writes = 0;
        wait(rst_n==1);

        forever begin
            #1000; // monitor every 1000ns
            $display("Time=%0t ns | Reads=%0d | Writes=%0d | Avg_Read_Lat=%0d | Avg_Write_Lat=%0d | Errors=%0d | Protocol_Error=%b",
                $time,
                uut.mon0.total_reads,
                uut.mon0.total_writes,
                uut.mon0.avg_read_latency,
                uut.mon0.avg_write_latency,
                uut.mon0.error_count,
                uut.mon0.protocol_error
            );

            last_reads = uut.mon0.total_reads;
            last_writes = uut.mon0.total_writes;
        end
    end

    // Optional: end simulation after some time
    initial begin
        #100000; // 100us
        $display("Simulation finished at time %0t ns", $time);
        $stop;
    end

endmodule*/

/*`timescale 1ns/1ps
module tb_top_axi_soc;

    // Clock / Reset
    reg clk;
    reg rst_n;

    // UART / LEDs (optional)
    wire uart_tx;
    wire [3:0] leds;

    // Instantiate DUT
    top_axi_soc #(
        .DATA_WIDTH(64),
        .ADDR_WIDTH(32),
        .ID_WIDTH(4),
        .LEN_WIDTH(8),
        .NUM_MASTERS(2),
        .NUM_SLAVES(2)
    ) uut (
        .clk(clk),
        .rst_n(rst_n),
        .uart_tx(uart_tx),
        .leds(leds)
    );

    // Clock generation: 100MHz
    initial clk = 0;
    always #5 clk = ~clk;

    // Reset sequence
    initial begin
        rst_n = 0;
        #20 rst_n = 1;
    end

    // -------------------------------
    // Waveform capture for all key signals
    // -------------------------------
    initial begin
        $dumpfile("axi_soc_wave.vcd");       // For GTKWave
        $dumpvars(0, tb_top_axi_soc);        // Dump everything in TB hierarchy
    end

    // -------------------------------
    // Internal wires for easy waveform/probe
    // -------------------------------
    wire [31:0] total_reads     = uut.mon0.total_reads;
    wire [31:0] total_writes    = uut.mon0.total_writes;
    wire [31:0] avg_read_latency  = uut.mon0.avg_read_latency;
    wire [31:0] avg_write_latency = uut.mon0.avg_write_latency;
    wire [31:0] error_count     = uut.mon0.error_count;
    wire        protocol_error  = uut.mon0.protocol_error;

    // Optional: probe master signals for waveform
    wire m0_awvalid = uut.m0_awvalid;
    wire m0_awready = uut.m0_awready;
    wire [63:0] m0_wdata = uut.m0_wdata;
    wire m0_wvalid = uut.m0_wvalid;
    wire m0_wready = uut.m0_wready;
    wire [63:0] m0_rdata = uut.m0_rdata;
    wire m0_rvalid = uut.m0_rvalid;
    wire m0_rready = uut.m0_rready;

    // Similarly for slave 0
    wire s0_awvalid = uut.s0_awvalid;
    wire s0_awready = uut.s0_awready;
    wire [63:0] s0_wdata = uut.s0_wdata;
    wire s0_wvalid = uut.s0_wvalid;
    wire s0_wready = uut.s0_wready;
    wire [63:0] s0_rdata = uut.s0_rdata;
    wire s0_rvalid = uut.s0_rvalid;
    wire s0_rready = uut.s0_rready;

    // -------------------------------
    // Monitor & Display outputs periodically
    // -------------------------------
    initial begin
        wait(rst_n==1);
        forever begin
            #1000; // every 1000 ns
            $display("Time=%0t | Reads=%0d | Writes=%0d | Avg_Rd_Lat=%0d | Avg_Wr_Lat=%0d | Errors=%0d | Prot_Err=%b",
                     $time, total_reads, total_writes, avg_read_latency, avg_write_latency, error_count, protocol_error);
        end
    end

    // -------------------------------
    // End simulation after some time
    // -------------------------------
    initial begin
        #200000; // 200 us
        $display("Simulation finished at %0t ns", $time);
        $stop;
    end

endmodule*/

/*`timescale 1ns/1ps
module tb_top_axi_soc;

    // Clock / Reset
    reg clk;
    reg rst_n;

    // UART / LEDs
    wire uart_tx;
    wire [3:0] leds;

    // Instantiate DUT
    top_axi_soc #(
        .DATA_WIDTH(64),
        .ADDR_WIDTH(32),
        .ID_WIDTH(4),
        .LEN_WIDTH(8),
        .NUM_MASTERS(2),
        .NUM_SLAVES(2)
    ) uut (
        .clk(clk),
        .rst_n(rst_n),
        .uart_tx(uart_tx),
        .leds(leds)
    );

    // Clock generation: 100 MHz
    initial clk = 0;
    always #5 clk = ~clk;

    // Reset sequence
    initial begin
        rst_n = 0;
        #20 rst_n = 1;
    end

    // -------------------------------
    // Initialize slave memories
    // -------------------------------
    integer i;
    initial begin
        wait(rst_n==1);
        for(i=0; i<1024; i=i+1) uut.sram0.mem[i]   = { $urandom, $urandom };
        for(i=0; i<256;  i=i+1) uut.periph1.mem[i] = { $urandom, $urandom };
    end

    // -------------------------------
    // Master burst transaction generator
    // -------------------------------
    reg [7:0] burst_len0, burst_len1;
    integer j;

    initial begin
        wait(rst_n==1);

        // Set RREADY/BREADY
        uut.master0.rready <= 1; uut.master0.bready <= 1;
        uut.master1.rready <= 1; uut.master1.bready <= 1;

        forever begin
            // --- MASTER0 write burst ---
            burst_len0 = ($urandom % 8) + 1; // 1~8 beats
            uut.master0.awvalid <= 1;
            uut.master0.awaddr  <= $urandom % 1024;
            uut.master0.awlen   <= burst_len0 - 1;
            @(posedge clk);
            uut.master0.awvalid <= 0;
            for(j=0; j<burst_len0; j=j+1) begin
                uut.master0.wdata  <= { $urandom, $urandom };
                uut.master0.wvalid <= 1;
                uut.master0.wlast  <= (j==burst_len0-1);
                @(posedge clk);
                uut.master0.wvalid <= 0;
            end

            // --- MASTER1 read burst ---
            burst_len1 = ($urandom % 8) + 1; // 1~8 beats
            uut.master1.arvalid <= 1;
            uut.master1.araddr  <= $urandom % 1024;
            uut.master1.arlen   <= burst_len1 - 1;
            @(posedge clk);
            uut.master1.arvalid <= 0;

            repeat(10) @(posedge clk); // wait some cycles before next bursts
        end
    end

    // -------------------------------
    // Waveform capture
    // -------------------------------
    initial begin
        $dumpfile("axi_soc_wave.vcd");
        $dumpvars(0, tb_top_axi_soc);
    end

    // -------------------------------
    // Compact TCL console table with burst monitoring
    // -------------------------------
    initial begin
        wait(rst_n==1);
        $display("---- AXI SOC 64-bit Burst Simulation ----");
        forever begin
            #500;
            $display("Time=%0t ns | LED=%b | UART=%b", $time, leds, uart_tx);
            $display("M0:AWV=%b WVAL=%b WDATA=%016h | M1:ARV=%b RVALID=%b RDATA=%016h",
                     uut.master0.awvalid, uut.master0.wvalid, uut.master0.wdata,
                     uut.master1.arvalid, uut.master1.rvalid, uut.master1.rdata);
            $display("S0:WREADY=%b RVALID=%b RDATA=%016h | S1:WREADY=%b RVALID=%b RDATA=%016h",
                     uut.s0_wready, uut.s0_rvalid, uut.s0_rdata,
                     uut.s1_wready, uut.s1_rvalid, uut.s1_rdata);
            $display("BUS MON:Reads=%0d Writes=%0d AvgRd=%0d AvgWr=%0d Errors=%0d ProtErr=%b",
                     uut.mon0.total_reads,
                     uut.mon0.total_writes,
                     uut.mon0.avg_read_latency,
                     uut.mon0.avg_write_latency,
                     uut.mon0.error_count,
                     uut.mon0.protocol_error);
            $display("-------------------------------------------------------------");
        end
    end

    // -------------------------------
    // End simulation
    // -------------------------------
    initial begin
        #1000000; // 1 ms
        $display("Simulation finished at %0t ns", $time);
        $stop;
    end

endmodule*/

/*`timescale 1ns/1ps
module tb_top_axi_soc;

    // Clock / Reset
    reg clk;
    reg rst_n;

    // UART / LEDs
    wire uart_tx;
    wire [3:0] leds;

    // Instantiate DUT
    top_axi_soc #(
        .DATA_WIDTH(64),
        .ADDR_WIDTH(32),
        .ID_WIDTH(4),
        .LEN_WIDTH(8),
        .NUM_MASTERS(2),
        .NUM_SLAVES(2)
    ) uut (
        .clk(clk),
        .rst_n(rst_n),
        .uart_tx(uart_tx),
        .leds(leds)
    );

    // Clock generation: 100 MHz
    initial clk = 0;
    always #5 clk = ~clk;

    // Reset sequence
    initial begin
        rst_n = 0;
        #20 rst_n = 1;
    end

    // -------------------------------
    // Initialize slave memories
    // -------------------------------
    integer i;
    initial begin
        wait(rst_n==1);
        for(i=0; i<1024; i=i+1) uut.sram0.mem[i]   = { $urandom, $urandom };
        for(i=0; i<256;  i=i+1) uut.periph1.mem[i] = { $urandom, $urandom };
    end

      
    // -------------------------------
    // Master burst transaction generator
    // -------------------------------
    reg [7:0] burst_len0, burst_len1;
    integer j;

    initial begin
        wait(rst_n==1);

        // Set RREADY/BREADY
        uut.master0.rready <= 1; uut.master0.bready <= 1;
        uut.master1.rready <= 1; uut.master1.bready <= 1;

        forever begin
            // --- MASTER0 write burst ---
            burst_len0 = ($urandom % 8) + 1; // 1~8 beats
            uut.master0.awvalid <= 1;
            uut.master0.awaddr  <= $urandom % 1024;
            uut.master0.awlen   <= burst_len0 - 1;
            @(posedge clk);
            uut.master0.awvalid <= 0;

            $display("Time=%0t ns | MASTER0 WRITE BURST: Len=%0d | Addr=%0h", $time, burst_len0, uut.master0.awaddr);
            for(j=0; j<burst_len0; j=j+1) begin
                uut.master0.wdata  <= { $urandom, $urandom };
                uut.master0.wvalid <= 1;
                uut.master0.wlast  <= (j==burst_len0-1);
                @(posedge clk);
                $display("  Beat %0d: WDATA=%016h WVALID=%b WREADY=%b", j, uut.master0.wdata, uut.master0.wvalid, uut.s0_wready);
                uut.master0.wvalid <= 0;
            end

            // --- MASTER1 read burst ---
            burst_len1 = ($urandom % 8) + 1; // 1~8 beats
            uut.master1.arvalid <= 1;
            uut.master1.araddr  <= $urandom % 1024;
            uut.master1.arlen   <= burst_len1 - 1;
            @(posedge clk);
            uut.master1.arvalid <= 0;

            $display("Time=%0t ns | MASTER1 READ BURST: Len=%0d | Addr=%0h", $time, burst_len1, uut.master1.araddr);
            for(j=0; j<burst_len1; j=j+1) begin
                @(posedge clk);
                $display("  Beat %0d: RDATA=%016h RVALID=%b RREADY=%b", j, uut.master1.rdata, uut.master1.rvalid, uut.master1.rready);
            end

            repeat(10) @(posedge clk); // wait some cycles before next bursts
        end
    end

    // -------------------------------
    // Waveform capture
    // -------------------------------
    initial begin
        $dumpfile("axi_soc_wave.vcd");
        $dumpvars(0, tb_top_axi_soc);

        // Internal DUT signals
        $dumpvars(1, uut.mon0.total_reads);
        $dumpvars(1, uut.mon0.total_writes);
        $dumpvars(1, uut.mon0.avg_read_latency);
        $dumpvars(1, uut.mon0.avg_write_latency);
        $dumpvars(1, uut.mon0.error_count);
        $dumpvars(1, uut.mon0.protocol_error);

        $dumpvars(1, uut.m0_wdata);
        $dumpvars(1, uut.m0_rdata);
        $dumpvars(1, uut.s0_wdata);
        $dumpvars(1, uut.s0_rdata);
        $dumpvars(1, uut.s1_wdata);
        $dumpvars(1, uut.s1_rdata);
    end

    // -------------------------------
    // TCL console summary
    // -------------------------------
    initial begin
        wait(rst_n==1);
        forever begin
            #1000;
            $display("Time=%0t ns | LED=%b | UART=%b", $time, leds, uart_tx);
            $display("BUS MONITOR: Reads=%0d Writes=%0d AvgRd=%0d AvgWr=%0d Errors=%0d ProtErr=%b",
                     uut.mon0.total_reads,
                     uut.mon0.total_writes,
                     uut.mon0.avg_read_latency,
                     uut.mon0.avg_write_latency,
                     uut.mon0.error_count,
                     uut.mon0.protocol_error);
            $display("-------------------------------------------------------------");
        end
    end

    // -------------------------------
    // End simulation
    // -------------------------------
    initial begin
        #1000000; // 1 ms
        $display("Simulation finished at %0t ns", $time);
        $stop;
    end

endmodule*/
`timescale 1ns/1ps
module tb_top_axi_soc;

    // Clock / Reset
    reg clk;
    reg rst_n;

    // UART / LEDs
    wire uart_tx;
    wire [3:0] leds;

    // Instantiate DUT
    top_axi_soc #(
        .DATA_WIDTH(64),
        .ADDR_WIDTH(32),
        .ID_WIDTH(4),
        .LEN_WIDTH(8),
        .NUM_MASTERS(2),
        .NUM_SLAVES(2)
    ) uut (
        .clk(clk),
        .rst_n(rst_n),
        .uart_tx(uart_tx),
        .leds(leds)
    );

    // Clock generation: 100 MHz
    initial clk = 0;
    always #5 clk = ~clk;

    // Reset sequence
    initial begin
        rst_n = 0;
        #20 rst_n = 1;
    end

    // -------------------------------
    // Initialize slave memories
    // -------------------------------
    integer i;
    initial begin
        wait(rst_n==1);
        for(i=0; i<1024; i=i+1) uut.sram0.mem[i]   = { $urandom, $urandom };
        for(i=0; i<256;  i=i+1) uut.periph1.mem[i] = { $urandom, $urandom };
    end

    // -------------------------------
    // Store MASTER0 writes for MASTER1 reads
    // -------------------------------
    reg [31:0] write_addr [0:1023];
    reg [63:0] write_data [0:1023];
    integer write_ptr;

    initial write_ptr = 0;

    // -------------------------------
    // Master burst transaction generator
    // -------------------------------
    reg [7:0] burst_len0, burst_len1;
    integer j;

    initial begin
        wait(rst_n==1);

        // Set RREADY/BREADY
        uut.master0.rready <= 1; uut.master0.bready <= 1;
        uut.master1.rready <= 1; uut.master1.bready <= 1;

        forever begin
            // --- MASTER0 write burst ---
            burst_len0 = ($urandom % 8) + 1; // 1~8 beats
            uut.master0.awvalid <= 1;
            uut.master0.awaddr  <= $urandom % 1024;
            uut.master0.awlen   <= burst_len0 - 1;
            @(posedge clk);
            uut.master0.awvalid <= 0;

            $display("Time=%0t ns | MASTER0 WRITE BURST: Len=%0d | Addr=%0h", $time, burst_len0, uut.master0.awaddr);
            for(j=0; j<burst_len0; j=j+1) begin
                uut.master0.wdata  <= { $urandom, $urandom };
                write_data[write_ptr] <= uut.master0.wdata;
                write_addr[write_ptr] <= uut.master0.awaddr + j;
                write_ptr = write_ptr + 1;

                uut.master0.wvalid <= 1;
                uut.master0.wlast  <= (j==burst_len0-1);
                @(posedge clk);
                $display("  Beat %0d: WDATA=%016h WVALID=%b WREADY=%b", j, uut.master0.wdata, uut.master0.wvalid, uut.s0_wready);
                uut.master0.wvalid <= 0;
            end

            // --- MASTER1 read burst from previously written addresses ---
            if (write_ptr > 0) begin
                burst_len1 = ($urandom % (write_ptr>8 ? 8 : write_ptr)) + 1; // 1~8 beats
                uut.master1.arvalid <= 1;
                uut.master1.araddr  <= write_addr[write_ptr - burst_len1];
                uut.master1.arlen   <= burst_len1 - 1;
                @(posedge clk);
                uut.master1.arvalid <= 0;

                $display("Time=%0t ns | MASTER1 READ BURST: Len=%0d | Addr=%0h", $time, burst_len1, uut.master1.araddr);
                for(j=0; j<burst_len1; j=j+1) begin
                    @(posedge clk);
                    $display("  Beat %0d: RDATA=%016h RVALID=%b RREADY=%b",
                             j,
                             uut.sram0.mem[write_addr[write_ptr - burst_len1 + j]], // show correct data
                             uut.master1.rvalid,
                             uut.master1.rready);
                end
            end

            repeat(10) @(posedge clk); // wait cycles before next bursts
        end
    end

    // -------------------------------
    // Waveform capture
    // -------------------------------
    initial begin
        $dumpfile("axi_soc_wave.vcd");
        $dumpvars(0, tb_top_axi_soc);
    end

    // -------------------------------
    // TCL console summary
    // -------------------------------
    initial begin
        wait(rst_n==1);
        forever begin
            #1000;
            $display("Time=%0t ns | LED=%b | UART=%b", $time, leds, uart_tx);
            $display("BUS MONITOR: Reads=%0d Writes=%0d AvgRd=%0d AvgWr=%0d Errors=%0d ProtErr=%b",
                     uut.mon0.total_reads,
                     uut.mon0.total_writes,
                     uut.mon0.avg_read_latency,
                     uut.mon0.avg_write_latency,
                     uut.mon0.error_count,
                     uut.mon0.protocol_error);
            $display("-------------------------------------------------------------");
        end
    end

    // -------------------------------
    // End simulation
    // -------------------------------
    initial begin
        #1000000; // 1 ms
        $display("Simulation finished at %0t ns", $time);
        $stop;
    end

endmodule
