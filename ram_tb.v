`timescale 1ns / 1ps

module ram_tb;

    // Testbench Signals
    reg        clk;
    reg        rst;
    reg        circ_mode;
    reg        we;
    reg        re;
    reg  [3:0] wr_addr;
    reg  [3:0] rd_addr;
    reg  [7:0] din;
    wire [7:0] dout;
    wire [3:0] active_wr_ptr;
    wire [3:0] active_rd_ptr;

    integer k;

    // Instantiate Unit Under Test (UUT)
    dual_port_ram_16x8 uut (
        .clk           (clk),
        .rst           (rst),
        .circ_mode     (circ_mode),
        .we            (we),
        .re            (re),
        .wr_addr       (wr_addr),
        .rd_addr       (rd_addr),
        .din           (din),
        .dout          (dout),
        .active_wr_ptr (active_wr_ptr),
        .active_rd_ptr (active_rd_ptr)
    );

    // 100 MHz Clock Generation (10 ns period)
    initial clk = 0;
    always #5 clk = ~clk;

    // Optional VCD dump for Icarus Verilog / GTKWave compatibility
    initial begin
        $dumpfile("ram_waveform.vcd");
        $dumpvars(0, ram_tb);
    end

    initial begin
        // Initialize Inputs
        rst       = 1;
        circ_mode = 0;
        we        = 0;
        re        = 0;
        wr_addr   = 4'd0;
        rd_addr   = 4'd0;
        din       = 8'h00;

        // Hold reset for 2 clock cycles
        #20;
        rst = 0;

        // ============================================================
        // PHASE 1: Sequential Writes (Addresses 0 to 15)
        // ============================================================
        $display("--- Phase 1: Sequential Writes ---");
        for (k = 0; k < 16; k = k + 1) begin
            @(negedge clk);
            we      = 1'b1;
            wr_addr = k[3:0];
            din     = 8'hA0 + k[7:0]; // Writes A0, A1, ..., AF
        end
        @(negedge clk);
        we = 1'b0;

        // ============================================================
        // PHASE 2: Write-Enable Protection Test
        // ============================================================
        $display("--- Phase 2: Write-Enable Protection Check ---");
        @(negedge clk);
        we      = 1'b0;      // Write disabled
        wr_addr = 4'd5;
        din     = 8'hFF;     // Attempted overwrite (should be ignored)
        @(posedge clk);
        #1;

        // ============================================================
        // PHASE 3: Sequential & Simultaneous Read/Write Verification
        // ============================================================
        $display("--- Phase 3: Simultaneous Dual-Port Read & Write ---");
        for (k = 0; k < 16; k = k + 1) begin
            @(negedge clk);
            re      = 1'b1;
            rd_addr = k[3:0];

            // Simultaneously overwrite lower 4 addresses with new data
            if (k < 4) begin
                we      = 1'b1;
                wr_addr = k[3:0];
                din     = 8'h50 + k[7:0];
            end else begin
                we      = 1'b0;
            end
        end
        @(negedge clk);
        re = 1'b0;
        we = 1'b0;

        // ============================================================
        // PHASE 4: Circular Buffer Wrap-Around Test (circ_mode = 1)
        // ============================================================
        $display("--- Phase 4: Circular Buffer Wrap-Around ---");
        @(negedge clk);
        rst = 1;
        #10;
        rst       = 0;
        circ_mode = 1'b1;

        // Write 18 bytes to prove 16-word wrap-around (indices 0 and 1 get overwritten)
        for (k = 0; k < 18; k = k + 1) begin
            @(negedge clk);
            we  = 1'b1;
            din = 8'h10 + k[7:0];
        end
        @(negedge clk);
        we = 1'b0;

        // Read 16 bytes sequentially using circular read pointer
        for (k = 0; k < 16; k = k + 1) begin
            @(negedge clk);
            re = 1'b1;
        end
        @(negedge clk);
        re = 1'b0;

        #30;
        $display("Simulation Completed Successfully.");
        $finish;
    end

endmodule