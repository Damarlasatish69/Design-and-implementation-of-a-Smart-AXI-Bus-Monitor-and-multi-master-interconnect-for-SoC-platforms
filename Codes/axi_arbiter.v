/*`timescale 1ns/1ps
module axi_arbiter #(
    parameter NUM_MASTERS = 2
)(
    input  wire clk,
    input  wire rst_n,
    input  wire [NUM_MASTERS-1:0] req,
    output reg  [NUM_MASTERS-1:0] grant
);

    reg [$clog2(NUM_MASTERS)-1:0] last_grant;
    integer i;
    integer idx;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            last_grant <= 0;
            grant <= 0;
        end else begin
            grant <= 0;
            for (i = 1; i <= NUM_MASTERS; i = i + 1) begin
                idx = (last_grant + i) % NUM_MASTERS;
                if (req[idx]) begin
                    grant[idx] <= 1;
                    last_grant <= idx;
                    i = NUM_MASTERS + 1; // exit loop
                end
            end
        end
    end
endmodule*/

`timescale 1ns/1ps
module axi_arbiter #(
    parameter NUM_MASTERS = 2
)(
    input  wire clk,
    input  wire rst_n,
    input  wire [NUM_MASTERS-1:0] req,
    output reg  [NUM_MASTERS-1:0] grant
);

    reg [$clog2(NUM_MASTERS)-1:0] last_grant;
    integer i, idx;
    reg granted_flag;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            last_grant <= 0;
            grant <= 0;
        end else begin
            grant <= 0;
            granted_flag = 0;
            for (i = 1; i <= NUM_MASTERS; i = i + 1) begin
                idx = (last_grant + i) % NUM_MASTERS;
                if (req[idx] && !granted_flag) begin
                    grant[idx] <= 1;
                    last_grant <= idx;
                    granted_flag = 1; // exit loop logically
                end
            end
        end
    end

endmodule

