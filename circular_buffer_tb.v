`timescale 1ns / 1ps

module circular_buffer_tb;

    reg        clk;
    reg        rst;
    reg        we;
    reg        re;
    reg  [7:0] din;
    wire [7:0] dout;
    wire       full;
    wire       empty;
    wire [4:0] count;

    integer k;

    circular_buffer_16x8 uut (
        .clk   (clk),
        .rst   (rst),
        .we    (we),
        .re    (re),
        .din   (din),
        .dout  (dout),
        .full  (full),
        .empty (empty),
        .count (count)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("circ_buf.vcd");
        $dumpvars(0, circular_buffer_tb);
    end

    initial begin
        rst = 1;
        we  = 0;
        re  = 0;
        din = 8'h00;
        #20;
        rst = 0;

        // 1. Fill all 16 slots + attempt 2 overflow writes
        for (k = 0; k < 18; k = k + 1) begin
            @(negedge clk);
            we  = 1'b1;
            din = 8'hC0 + k[7:0]; // C0..CF stored; D0, D1 rejected because full=1
        end
        @(negedge clk);
        we = 1'b0;

        // 2. Read 6 bytes to free up slots 0..5
        for (k = 0; k < 6; k = k + 1) begin
            @(negedge clk);
            re = 1'b1;
        end
        @(negedge clk);
        re = 1'b0;

        // 3. Write 6 new bytes (wr_ptr wraps around 15 -> 0..5)
        for (k = 0; k < 6; k = k + 1) begin
            @(negedge clk);
            we  = 1'b1;
            din = 8'hE0 + k[7:0];
        end
        @(negedge clk);
        we = 1'b0;

        // 4. Drain remaining 16 bytes + attempt 1 underflow read
        for (k = 0; k < 17; k = k + 1) begin
            @(negedge clk);
            re = 1'b1;
        end
        @(negedge clk);
        re = 1'b0;

        #30;
        $finish;
    end

endmodule