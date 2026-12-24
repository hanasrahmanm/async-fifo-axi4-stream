
`timescale 1ns/1ps

module sync_r2w_tb;

    parameter int PTR_WIDTH = 6;

    logic wclk;
    logic rst_n;
    logic [PTR_WIDTH-1:0] rptr_gray;
    logic [PTR_WIDTH-1:0] rptr_gray_sync;

    sync_r2w #(
        .PTR_WIDTH(PTR_WIDTH)
    ) dut (
        .wclk(wclk),
        .rst_n(rst_n),
        .rptr_gray(rptr_gray),
        .rptr_gray_sync(rptr_gray_sync)
    );

    // Clock generation: 10 ns period
    initial wclk = 0;
    always #5 wclk = ~wclk;

    initial begin

        $dumpfile("sim/sync_r2w.vcd");
        $dumpvars(0, sync_r2w_tb);

        rst_n = 0;
        rptr_gray = 0;

        // Check reset while asserted
        #2;
        if (rptr_gray_sync !== 0)
            $fatal(1, "RESET FAILED");

        $display("RESET PASS");

        // Release reset
        @(negedge wclk);
        rst_n = 1;

        // TEST 1
        @(negedge wclk);
        rptr_gray = 6'b000001;

        @(posedge wclk);
        #1;

        if (rptr_gray_sync !== 0)
            $fatal(1, "STAGE 1 FAILED");

        @(posedge wclk);
        #1;

        if (rptr_gray_sync !== 6'b000001)
            $fatal(1, "TEST 1 FAILED");

        $display("TEST 1 PASS");

        // TEST 2
        @(negedge wclk);
        rptr_gray = 6'b000011;

        repeat (2) @(posedge wclk);
        #1;

        if (rptr_gray_sync !== 6'b000011)
            $fatal(1, "TEST 2 FAILED");

        $display("TEST 2 PASS");

        // TEST 3
        @(negedge wclk);
        rptr_gray = 6'b000010;

        repeat (2) @(posedge wclk);
        #1;

        if (rptr_gray_sync !== 6'b000010)
            $fatal(1, "TEST 3 FAILED");

        $display("TEST 3 PASS");

        // TEST 4
        @(negedge wclk);
        rptr_gray = 6'b000110;

        repeat (2) @(posedge wclk);
        #1;

        if (rptr_gray_sync !== 6'b000110)
            $fatal(1, "TEST 4 FAILED");

        $display("TEST 4 PASS");

        $display("-----------------------------");
        $display("ALL R2W TESTS PASSED");
        $display("-----------------------------");

        #20;
        $finish;
    end

endmodule
