`timescale 1ns / 1ps

module circular_buffer_16x8 (
    input  wire       clk,    // System clock
    input  wire       rst,    // Synchronous active-high reset
    input  wire       we,     // Write enable (push)
    input  wire       re,     // Read enable (pop)
    input  wire [7:0] din,    // 8-bit input data
    output reg  [7:0] dout,   // 8-bit output data
    output wire       full,   // High when 16 bytes are stored
    output wire       empty,  // High when 0 bytes are stored
    output reg  [4:0] count   // Number of valid bytes (0 to 16)
);

    // 16-word x 8-bit Dual-Port Memory Array
    reg [7:0] mem [0:15];

    // 4-bit Read and Write Pointers (naturally wrap 15 -> 0)
    reg [3:0] wr_ptr;
    reg [3:0] rd_ptr;

    // Status Flags
    assign empty = (count == 5'd0);
    assign full  = (count == 5'd16);

    // Valid Transaction Guards
    wire valid_wr = we && !full;
    wire valid_re = re && !empty;

    integer i;

    // Write Logic
    always @(posedge clk) begin
        if (rst) begin
            wr_ptr <= 4'd0;
            for (i = 0; i < 16; i = i + 1) begin
                mem[i] <= 8'h00;
            end
        end else if (valid_wr) begin
            mem[wr_ptr] <= din;
            wr_ptr      <= wr_ptr + 4'd1;
        end
    end

    // Read Logic
    always @(posedge clk) begin
        if (rst) begin
            rd_ptr <= 4'd0;
            dout   <= 8'h00;
        end else if (valid_re) begin
            dout   <= mem[rd_ptr];
            rd_ptr <= rd_ptr + 4'd1;
        end
    end

    // Occupancy Counter Logic
    always @(posedge clk) begin
        if (rst) begin
            count <= 5'd0;
        end else begin
            case ({valid_wr, valid_re})
                2'b10:   count <= count + 5'd1; // Write only
                2'b01:   count <= count - 5'd1; // Read only
                default: count <= count;        // Idle (00) or simultaneous R/W (11)
            endcase
        end
    end

endmodule