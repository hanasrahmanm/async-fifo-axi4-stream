`timescale 1ns/1ps

module sync_w2r_tb;

    parameter int PTR_WIDTH = 6;

    logic rd_clk;
    logic rd_rst_n;
    logic [PTR_WIDTH-1:0] wr_ptr_gray;
    logic [PTR_WIDTH-1:0] wr_ptr_gray_sync;

    sync_w2r #(
        .PTR_WIDTH(PTR_WIDTH)
    ) dut (
        .rd_clk(rd_clk),
        .rd_rst_n(rd_rst_n),
        .wr_ptr_gray(wr_ptr_gray),
        .wr_ptr_gray_sync(wr_ptr_gray_sync)
    );

    // Read clock: 14 ns period
    initial rd_clk = 0;
    always #7 rd_clk = ~rd_clk;

    initial begin
        rd_rst_n = 0;
        wr_ptr_gray = '0;

        $dumpfile("sim/sync_w2r.vcd");
        $dumpvars(0, sync_w2r_tb);

        #2;
        if (wr_ptr_gray_sync !== '0)
            $fatal(1, "FAIL: Reset check");

        $display("PASS: Reset check");

        @(negedge rd_clk);
        rd_rst_n = 1;

        check_pointer(6'b000001);
        check_pointer(6'b000011);
        check_pointer(6'b000101);
        check_pointer(6'b000110);
        check_pointer(6'b000111);

        $display("PASS: All sync_w2r tests passed");
        $finish;
    end

    task automatic check_pointer(
        input logic [PTR_WIDTH-1:0] expected
    );
        begin
            @(negedge rd_clk);
            wr_ptr_gray = expected;

            repeat (2) @(posedge rd_clk);
            #1;

            if (wr_ptr_gray_sync !== expected)
                $fatal(1, "FAIL: Expected %b, got %b",
                       expected, wr_ptr_gray_sync);
            else
                $display("PASS: Input=%b, Output=%b",
                         expected, wr_ptr_gray_sync);
        end
    endtask

endmodule