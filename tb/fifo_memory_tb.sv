
`timescale 1ns/1ps

module fifo_memory_tb;

    parameter DATA_WIDTH = 16;
    parameter DEPTH = 32;
    parameter ADDR_WIDTH = $clog2(DEPTH);

    logic wr_clk;
    logic rd_clk;
    logic rd_rst_n;

    logic wr_en;
    logic rd_en;

    logic [ADDR_WIDTH-1:0] wr_addr;
    logic [ADDR_WIDTH-1:0] rd_addr;

    logic [DATA_WIDTH-1:0] wr_data;
    logic wr_last;

    logic [DATA_WIDTH-1:0] rd_data;
    logic rd_last;

    integer errors;

    // DUT
    fifo_memory #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) dut (
        .wr_clk(wr_clk),
        .wr_en(wr_en),
        .wr_addr(wr_addr),
        .wr_data(wr_data),
        .wr_last(wr_last),

        .rd_clk(rd_clk),
        .rd_rst_n(rd_rst_n),
        .rd_en(rd_en),
        .rd_addr(rd_addr),
        .rd_data(rd_data),
        .rd_last(rd_last)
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

    initial begin
        wr_en = 0;
        rd_en = 0;
        wr_addr = 0;
        rd_addr = 0;
        wr_data = 0;
        wr_last = 0;
        rd_rst_n = 0;
        errors = 0;

        $dumpfile("sim/fifo_memory.vcd");
        $dumpvars(0, fifo_memory_tb);

        // Release read-side reset
        repeat (3) @(negedge rd_clk);
        rd_rst_n = 1;

        // --------------------------------
        // TEST 1: Write all 32 locations
        // --------------------------------

        $display("TEST 1: Writing 32 words");

        @(negedge wr_clk);

        wr_en = 1;

        for (integer i = 0; i < DEPTH; i = i + 1) begin

            wr_addr = i;
            wr_data = 16'hA000 + i;
            wr_last = (i == 7 || i == 31);

            @(negedge wr_clk);

        end

        wr_en = 0;

        $display("PASS: Write operation completed");

        // --------------------------------
        // TEST 2: Read all 32 locations
        // --------------------------------

        $display("TEST 2: Reading and checking data");

        @(negedge rd_clk);

        rd_en = 1;

        for (integer j = 0; j < DEPTH; j = j + 1) begin

            rd_addr = j;

            @(posedge rd_clk);
            #1;

            if (rd_data !== (16'hA000 + j)) begin
                $error("FAIL: Address %0d: Expected %h, Got %h",
                       j, (16'hA000 + j), rd_data);
                errors = errors + 1;
            end

            if (rd_last !== (j == 7 || j == 31)) begin
                $error("FAIL: TLAST mismatch at address %0d", j);
                errors = errors + 1;
            end

            @(negedge rd_clk);

        end

        rd_en = 0;

        // --------------------------------
        // TEST 3: Final result
        // --------------------------------

        if (errors == 0)
            $display("PASS: All 32 words and TLAST values verified");
        else
            $display("FAIL: Total errors = %0d", errors);

        $display("FIFO MEMORY TEST COMPLETED");

        #20;
        $finish;

    end

endmodule
