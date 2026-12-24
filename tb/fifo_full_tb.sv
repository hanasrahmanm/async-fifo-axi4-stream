
`timescale 1ns/1ps

module fifo_full_tb;

    localparam ADDR_WIDTH = 5;
    localparam PTR_WIDTH  = 6;
    localparam FIFO_DEPTH = 32;

    logic wr_clk;
    logic wr_rst_n;
    logic wr_en;
    logic full;

    logic [PTR_WIDTH-1:0] wr_ptr_bin;
    logic [PTR_WIDTH-1:0] rd_ptr_gray_sync;

    logic full_next;

    // Connect FULL output
    assign full = full_next;

    // DUT
    fifo_full #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .PTR_WIDTH(PTR_WIDTH)
    ) DUT (
        .wr_clk(wr_clk),
        .wr_rst_n(wr_rst_n),
        .wr_en(wr_en),
        .full(full),
        .wr_ptr_bin(wr_ptr_bin),
        .rd_ptr_gray_sync(rd_ptr_gray_sync),
        .full_next(full_next)
    );

    // Write clock: 10 ns period
    initial begin
        wr_clk = 0;
        forever #5 wr_clk = ~wr_clk;
    end

    // Model write pointer
    always_ff @(posedge wr_clk or negedge wr_rst_n) begin
        if (!wr_rst_n)
            wr_ptr_bin <= '0;
        else if (wr_en && !full)
            wr_ptr_bin <= wr_ptr_bin + 1'b1;
    end

    initial begin

        $dumpfile("sim/fifo_full.vcd");
        $dumpvars(0, fifo_full_tb);

        wr_rst_n = 0;
        wr_en = 0;
        rd_ptr_gray_sync = 0;

        // Reset
        repeat (2) @(negedge wr_clk);
        wr_rst_n = 1;

        // TEST 1: Initially not full
        @(negedge wr_clk);
        #1;

        if (full == 0)
            $display("TEST 1 PASSED: FIFO initially not full");
        else
            $display("TEST 1 FAILED");

        // TEST 2: Write 32 entries
        for (int i = 0; i < FIFO_DEPTH; i++) begin
            @(negedge wr_clk);
            wr_en = 1;
        end

        @(negedge wr_clk);
        wr_en = 0;
        #1;

        if (full == 1)
            $display("TEST 2 PASSED: FIFO became FULL");
        else
            $display("TEST 2 FAILED: FIFO did not become FULL");

        // TEST 3: One read becomes visible
        rd_ptr_gray_sync = 6'b000001;

        @(negedge wr_clk);
        #1;

        if (full == 0)
            $display("TEST 3 PASSED: FULL cleared after read");
        else
            $display("TEST 3 FAILED: FULL did not clear");

        $display("Write pointer = %b", wr_ptr_bin);
        $display("FULL status   = %b", full);

        $display("Simulation completed");
        $finish;
    end

endmodule
