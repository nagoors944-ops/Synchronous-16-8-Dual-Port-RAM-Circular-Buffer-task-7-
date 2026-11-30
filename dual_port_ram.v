`timescale 1ns / 1ps

module dual_port_ram_16x8 (
    input  wire       clk,        // System clock
    input  wire       rst,        // Active-high synchronous reset
    input  wire       circ_mode,  // 0: Direct Address RAM | 1: Circular Buffer Mode
    input  wire       we,         // Write Enable
    input  wire       re,         // Read Enable
    input  wire [3:0] wr_addr,    // External Write Address (used when circ_mode = 0)
    input  wire [3:0] rd_addr,    // External Read Address (used when circ_mode = 0)
    input  wire [7:0] din,        // 8-bit Data Input
    output reg  [7:0] dout,       // 8-bit Registered Data Output
    output wire [3:0] active_wr_ptr,
    output wire [3:0] active_rd_ptr
);

    // 16-word x 8-bit Dual-Port Memory Array
    reg [7:0] mem [0:15];

    // Internal Circular Buffer Pointers (4-bit naturally wraps at 15 -> 0)
    reg [3:0] wr_ptr;
    reg [3:0] rd_ptr;

    // Address Mux: Select between external address or circular buffer pointer
    assign active_wr_ptr = circ_mode ? wr_ptr : wr_addr;
    assign active_rd_ptr = circ_mode ? rd_ptr : rd_addr;

    integer i;

    // Synchronous Write & Pointer Management
    always @(posedge clk) begin
        if (rst) begin
            wr_ptr <= 4'd0;
            for (i = 0; i < 16; i = i + 1) begin
                mem[i] <= 8'h00;
            end
        end else if (we) begin
            mem[active_wr_ptr] <= din;
            if (circ_mode) begin
                wr_ptr <= wr_ptr + 4'd1; // Auto-wraps from 4'd15 to 4'd0
            end
        end
    end

    // Synchronous Read & Pointer Management
    always @(posedge clk) begin
        if (rst) begin
            rd_ptr <= 4'd0;
            dout   <= 8'h00;
        end else if (re) begin
            dout <= mem[active_rd_ptr];
            if (circ_mode) begin
                rd_ptr <= rd_ptr + 4'd1; // Auto-wraps from 4'd15 to 4'd0
            end
        end
    end

endmodule