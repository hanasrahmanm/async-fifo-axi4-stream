
`timescale 1ns/1ps

module fifo_empty_tb;

    localparam ADDR_WIDTH = 5;
    localparam PTR_WIDTH  = 6;
    logic rd_clk;
    logic rd_rst_n;
    logic rd_en;
    logic empty;
    logic [PTR_WIDTH-1:0] rd_ptr_bin;
    logic [PTR_WIDTH-1:0] wr_ptr_gray_sync;
    logic empty_next;
    // Connect EMPTY output
    assign empty = empty_next;

    // DUT
    fifo_empty #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .PTR_WIDTH(PTR_WIDTH)
    ) DUT (
        .rd_clk(rd_clk),
        .rd_rst_n(rd_rst_n),
        .rd_en(rd_en),
        .empty(empty),
        .rd_ptr_bin(rd_ptr_bin),
        .wr_ptr_gray_sync(wr_ptr_gray_sync),
        .empty_next(empty_next)
    );

    // Read clock: 10 ns period
    initial begin
        rd_clk = 0;
        forever #5 rd_clk = ~rd_clk;
    end

    // Model read pointer
    always_ff @(posedge rd_clk or negedge rd_rst_n) begin
        if (!rd_rst_n)
            rd_ptr_bin <= '0;
        else if (rd_en && !empty)
            rd_ptr_bin <= rd_ptr_bin + 1'b1;
    end

    initial begin

        $dumpfile("sim/fifo_empty.vcd");
        $dumpvars(0, fifo_empty_tb);
        rd_rst_n = 0;
        rd_en = 0;
        wr_ptr_gray_sync = 0;

        // Reset
        repeat (2) @(negedge rd_clk);
        rd_rst_n = 1;

        // TEST 1: Initially EMPTY
        @(negedge rd_clk);
        #1;

        if (empty == 1)
            $display("TEST 1 PASSED: FIFO initially EMPTY");
        else
            $display("TEST 1 FAILED");

        // TEST 2: One write becomes visible
        // Binary write pointer = 1
        // Gray write pointer = 1
        wr_ptr_gray_sync = 6'b000001;
        wr_ptr_gray_sync = 6'b000011;
        wr_ptr_gray_sync = 6'b000101;
        wr_ptr_gray_sync = 6'b000111;

        @(negedge rd_clk);
        #1;

        if (empty == 0)
            $display("TEST 2 PASSED: EMPTY cleared after write");
        else
            $display("TEST 2 FAILED: EMPTY did not clear");

        // TEST 3: Read the available entry
        @(negedge rd_clk);
        rd_en = 1;

        @(negedge rd_clk);
        rd_en = 0;

        // Allow EMPTY logic to update
        @(negedge rd_clk);
        #1;

        if (empty == 1)
            $display("TEST 3 PASSED: FIFO EMPTY after read");
        else
            $display("TEST 3 FAILED: FIFO did not become EMPTY");

        $display("Read pointer = %b", rd_ptr_bin);
        $display("EMPTY status = %b", empty);
        $display("Simulation completed");
        $finish;
    end

endmodule
