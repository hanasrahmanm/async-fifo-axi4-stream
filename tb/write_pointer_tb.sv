
`timescale 1ns/1ps

module write_pointer_tb;

    parameter int ADDR_WIDTH = 5;
    parameter int PTR_WIDTH  = ADDR_WIDTH + 1;

    logic wr_clk;
    logic wr_rst_n;
    logic wr_en;
    logic full;

    logic [PTR_WIDTH-1:0] wr_ptr_bin;
    logic [PTR_WIDTH-1:0] wr_ptr_gray;

    // Instantiate the write pointer module
    write_pointer #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .PTR_WIDTH(PTR_WIDTH)
    ) dut (
        .wr_clk(wr_clk),
        .wr_rst_n(wr_rst_n),
        .wr_en(wr_en),
        .full(full),
        .wr_ptr_bin(wr_ptr_bin),
        .wr_ptr_gray(wr_ptr_gray)
    );

    // Generate 10 ns clock
    initial wr_clk = 0;
    always #5 wr_clk = ~wr_clk;

    // Test stimulus
    initial begin
        $dumpfile("sim/write_pointer.vcd");
        $dumpvars(0, write_pointer_tb);

        // Initial values
        wr_rst_n = 0;
        wr_en    = 0;
        full     = 0;

        // Reset
        #12;
        wr_rst_n = 1;

        // Enable writing
        repeat (5) begin
            @(negedge wr_clk);
            wr_en = 1;
        end

        // Disable writing
        @(negedge wr_clk);
        wr_en = 0;

        // Pointer should hold its value
        repeat (2) @(negedge wr_clk);

        // Try writing while FIFO is full
        wr_en = 1;
        full  = 1;

        repeat (3) @(negedge wr_clk);

        // Allow writing again
        full = 0;

        repeat (3) @(negedge wr_clk);

        // Finish simulation
        @(negedge wr_clk);
        wr_en = 0;

        #10;
        $finish;
    end

    // Display pointer values
    initial begin
        $monitor(
            "Time=%0t | Reset=%b | wr_en=%b | full=%b | Binary=%b | Gray=%b",
            $time, wr_rst_n, wr_en, full,
            wr_ptr_bin, wr_ptr_gray
        );
    end

endmodule
