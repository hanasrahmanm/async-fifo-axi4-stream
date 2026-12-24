`timescale 1ns/1ps

module read_pointer_tb;

    parameter int ADDR_WIDTH = 5;
    parameter int PTR_WIDTH  = ADDR_WIDTH + 1;

    logic rd_clk;
    logic rd_rst_n;
    logic rd_en;
    logic empty;

    logic [PTR_WIDTH-1:0] rd_ptr_bin;
    logic [PTR_WIDTH-1:0] rd_ptr_gray;

    // Instantiate the read pointer module
    read_pointer #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .PTR_WIDTH(PTR_WIDTH)
    ) dut (
        .rd_clk(rd_clk),
        .rd_rst_n(rd_rst_n),
        .rd_en(rd_en),
        .empty(empty),
        .rd_ptr_bin(rd_ptr_bin),
        .rd_ptr_gray(rd_ptr_gray)
    );

    // Generate 10 ns clock
    initial rd_clk = 0;
    always #5 rd_clk = ~rd_clk;

    // Test stimulus
    initial begin
        $dumpfile("sim/read_pointer.vcd");
        $dumpvars(0, read_pointer_tb);

        // Initial values
        rd_rst_n = 0;
        rd_en    = 0;
        empty    = 1;

        // Reset
        #12;
        rd_rst_n = 1;

        // Enable reading for 5 clock cycles
        // FIFO is not empty
        empty = 0;

        repeat (5) begin
            @(negedge rd_clk);
            rd_en = 1;
        end

        // Disable reading
        @(negedge rd_clk);
        rd_en = 0;

        // Pointer should hold its value
        repeat (2) @(negedge rd_clk);

        // Enable reading while FIFO is empty
        rd_en = 1;
        empty = 1;

        repeat (3) @(negedge rd_clk);

        // Allow reading again
        empty = 0;

        repeat (3) @(negedge rd_clk);

        // Finish simulation
        @(negedge rd_clk);
        rd_en = 0;
        #10;
        $finish;
    end

    // Display pointer values
    initial begin
        $monitor(
            "Time=%0t | Reset=%b | rd_en=%b | empty=%b | Binary=%b | Gray=%b",
            $time, rd_rst_n, rd_en, empty, rd_ptr_bin, rd_ptr_gray
        );
    end

endmodule