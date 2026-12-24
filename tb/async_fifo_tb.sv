
`timescale 1ns/1ps

module async_fifo_tb;

    parameter DATA_WIDTH = 16;
    parameter FIFO_DEPTH = 32;

    logic wr_clk;
    logic rd_clk;

    logic wr_rst_n;
    logic rd_rst_n;

    logic wr_en;
    logic rd_en;

    logic [DATA_WIDTH-1:0] wr_data;
    logic wr_last;

    logic [DATA_WIDTH-1:0] rd_data;
    logic rd_last;

    logic full;
    logic empty;

    integer i;
    integer errors;

    // DUT: Device Under Test
    async_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .FIFO_DEPTH(FIFO_DEPTH)
    ) dut (
        .wr_clk(wr_clk),
        .wr_rst_n(wr_rst_n),
        .wr_en(wr_en),
        .wr_data(wr_data),
        .wr_last(wr_last),
        .full(full),

        .rd_clk(rd_clk),
        .rd_rst_n(rd_rst_n),
        .rd_en(rd_en),
        .rd_data(rd_data),
        .rd_last(rd_last),
        .empty(empty)
    );

    // Write clock: 10 ns period
    initial begin
        wr_clk = 0;
        forever #5 wr_clk = ~wr_clk;
    end

    // Read clock: 14 ns period
    initial begin
        rd_clk = 0;
        forever #7 rd_clk = ~rd_clk;
    end

    // Main test
    initial begin

        errors = 0;

        wr_rst_n = 0;
        rd_rst_n = 0;

        wr_en = 0;
        rd_en = 0;

        wr_data = 0;
        wr_last = 0;
        $display("starting testbench");
        $dumpfile("sim/async_fifo.vcd");
        $dumpvars(0, async_fifo_tb);

        // -------------------------
        // 1. RESET TEST
        // -------------------------

        #20;

        wr_rst_n = 1;
        rd_rst_n = 1;

        repeat (3) @(posedge rd_clk);
        #1;

        if (empty && !full)
            $display("PASS: Reset test");
        else begin
            $display("FAIL: Reset test");
            errors = errors + 1;
        end

        // -------------------------
        // 2. WRITE 32 VALUES
        // -------------------------

        $display("Starting write test");

        for (i = 0; i < FIFO_DEPTH; i = i + 1) begin

            @(negedge wr_clk);

            wr_en = 1;
            wr_data = 16'h1000 + i;

            if (i == FIFO_DEPTH-1)
                wr_last = 1;
            else
                wr_last = 0;

        end

        @(negedge wr_clk);
        wr_en = 0;
        wr_last = 0;

        // -------------------------
        // 3. FULL TEST
        // -------------------------

        #1;

        if (full) begin
            $display("PASS: FIFO FULL detected");
        end
        else begin
            $display("FAIL: FIFO FULL not detected");
            errors = errors + 1;
        end

        // Try writing when full
        @(negedge wr_clk);

        wr_en = 1;
        wr_data = 16'hFFFF;

        @(negedge wr_clk);

        wr_en = 0;

        // -------------------------
        // 4. WAIT FOR EMPTY TO CLEAR
        // -------------------------

        repeat (3) @(posedge rd_clk);

        #1;

        if (!empty)
            $display("PASS: FIFO EMPTY cleared");
        else begin
            $display("FAIL: FIFO still empty");
            errors = errors + 1;
        end

        // -------------------------
        // 5. READ AND CHECK DATA
        // -------------------------

        $display("Starting read and data integrity test");

        for (i = 0; i < FIFO_DEPTH; i = i + 1) begin

            @(negedge rd_clk);
            rd_en = 1;

            @(posedge rd_clk);
            #1;

            if (rd_data !== (16'h1000 + i)) begin
                $display(
                    "FAIL: Data mismatch at index %0d. Expected=%h Actual=%h",
                    i, (16'h1000 + i), rd_data
                );

                errors = errors + 1;
            end

            if (rd_last !== (i == FIFO_DEPTH-1)) begin
                $display("FAIL: TLAST mismatch at index %0d", i);
                errors = errors + 1;
            end

        end

        @(negedge rd_clk);
        rd_en = 0;

        // -------------------------
        // 6. EMPTY TEST
        // -------------------------

        #1;

        if (empty)
            $display("PASS: FIFO EMPTY detected");
        else begin
            $display("FAIL: FIFO EMPTY not detected");
            errors = errors + 1;
        end

        // -------------------------
        // FINAL RESULT
        // -------------------------

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("TEST FAILED: %0d errors", errors);

        #20;
        $finish;

    end

endmodule
