
`timescale 1ns/1ps

module fifo_pointers_tb;

    localparam int ADDR_WIDTH = 5;
    localparam int PTR_WIDTH  = ADDR_WIDTH + 1;
    localparam int PTR_MOD    = 1 << PTR_WIDTH;

    logic wr_clk, wr_rst_n, wr_en, full;
    logic rd_clk, rd_rst_n, rd_en, empty;

    logic [PTR_WIDTH-1:0] wr_ptr_bin;
    logic [PTR_WIDTH-1:0] wr_ptr_gray;
    logic [PTR_WIDTH-1:0] rd_ptr_bin;
    logic [PTR_WIDTH-1:0] rd_ptr_gray;

    logic [PTR_WIDTH-1:0] exp_wr_bin;
    logic [PTR_WIDTH-1:0] exp_rd_bin;

    integer errors;
    integer i;

    // Device under test
    fifo_pointers #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .PTR_WIDTH(PTR_WIDTH)
    ) dut (
        .wr_clk(wr_clk),
        .wr_rst_n(wr_rst_n),
        .wr_en(wr_en),
        .full(full),
        .wr_ptr_bin(wr_ptr_bin),
        .wr_ptr_gray(wr_ptr_gray),

        .rd_clk(rd_clk),
        .rd_rst_n(rd_rst_n),
        .rd_en(rd_en),
        .empty(empty),
        .rd_ptr_bin(rd_ptr_bin),
        .rd_ptr_gray(rd_ptr_gray)
    );

    // Independent clocks
    initial wr_clk = 1'b0;
    always #5 wr_clk = ~wr_clk;  // 10 ns period

    initial rd_clk = 1'b0;
    always #7 rd_clk = ~rd_clk;  // 14 ns period

    // Check both pointers and Gray-code outputs
    task automatic check_state;
        logic [PTR_WIDTH-1:0] exp_wr_gray;
        logic [PTR_WIDTH-1:0] exp_rd_gray;
        begin
            exp_wr_gray = exp_wr_bin ^ (exp_wr_bin >> 1);
            exp_rd_gray = exp_rd_bin ^ (exp_rd_bin >> 1);

            if (wr_ptr_bin !== exp_wr_bin ||
                wr_ptr_gray !== exp_wr_gray) begin
                $display("FAIL WRITE: expected bin=%b gray=%b, got bin=%b gray=%b",
                         exp_wr_bin, exp_wr_gray,
                         wr_ptr_bin, wr_ptr_gray);
                errors = errors + 1;
            end

            if (rd_ptr_bin !== exp_rd_bin ||
                rd_ptr_gray !== exp_rd_gray) begin
                $display("FAIL READ: expected bin=%b gray=%b, got bin=%b gray=%b",
                         exp_rd_bin, exp_rd_gray,
                         rd_ptr_bin, rd_ptr_gray);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        // Initial values
        wr_rst_n = 1'b1;
        rd_rst_n = 1'b1;
        wr_en = 1'b0;
        rd_en = 1'b0;
        full = 1'b0;
        empty = 1'b0;

        exp_wr_bin = '0;
        exp_rd_bin = '0;
        errors = 0;

        $dumpfile("fifo_pointers.vcd");
        $dumpvars(0, fifo_pointers_tb);

        // Assert asynchronous resets
        #2;
        wr_rst_n = 1'b0;
        rd_rst_n = 1'b0;
        #1;
        check_state();

        // Release resets away from clock edges
        @(negedge wr_clk);
        wr_rst_n = 1'b1;

        @(negedge rd_clk);
        rd_rst_n = 1'b1;

        // 1. Both pointers hold when enables are low
        repeat (2) @(negedge wr_clk);
        repeat (2) @(negedge rd_clk);
        check_state();

        // 2. Write pointer must hold when full
        wr_en = 1'b1;
        full = 1'b1;

        repeat (2) begin
            @(posedge wr_clk);
            #1;
            check_state();
        end

        // 3. Write pointer advances when enabled and not full
        @(negedge wr_clk);
        full = 1'b0;

        for (i = 0; i < PTR_MOD; i = i + 1) begin
            @(posedge wr_clk);
            #1;
            exp_wr_bin = exp_wr_bin + 1'b1;
            check_state();
            @(negedge wr_clk);
        end

        wr_en = 1'b0;

        // 4. Read pointer must hold when empty
        rd_en = 1'b1;
        empty = 1'b1;

        repeat (2) begin
            @(posedge rd_clk);
            #1;
            check_state();
        end

        // 5. Read pointer advances when enabled and not empty
        @(negedge rd_clk);
        empty = 1'b0;

        for (i = 0; i < PTR_MOD; i = i + 1) begin
            @(posedge rd_clk);
            #1;
            exp_rd_bin = exp_rd_bin + 1'b1;
            check_state();
            @(negedge rd_clk);
        end

        rd_en = 1'b0;

        // 6. Assert reset asynchronously again
        #2;
        wr_rst_n = 1'b0;
        rd_rst_n = 1'b0;
        exp_wr_bin = '0;
        exp_rd_bin = '0;
        #1;
        check_state();

        if (errors == 0)
            $display("PASS: Both pointer tests passed.");
        else
            $display("FAIL: %0d errors detected.", errors);

        $finish;
    end

endmodule
