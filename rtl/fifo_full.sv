`timescale 1ns/1ps
module fifo_full #(
    parameter int ADDR_WIDTH = 5,
    parameter int PTR_WIDTH  = ADDR_WIDTH + 1
)(
    input  logic                 wr_clk,
    input  logic                 wr_rst_n,
    input  logic                 wr_en,
    input  logic                 full,
    input  logic [PTR_WIDTH-1:0] wr_ptr_bin,
    input  logic [PTR_WIDTH-1:0] rd_ptr_gray_sync,
    output logic                 full_next
);

    logic [PTR_WIDTH-1:0] wr_ptr_bin_next;
    logic [PTR_WIDTH-1:0] wr_ptr_gray_next;
    logic [PTR_WIDTH-1:0] rd_ptr_gray_compare;

    // Calculate next write binary pointer
    always_comb begin
        wr_ptr_bin_next = wr_ptr_bin;

        if (wr_en && !full)
            wr_ptr_bin_next = wr_ptr_bin + 1'b1;
    end

    // Convert next binary pointer to Gray code
    assign wr_ptr_gray_next =
        wr_ptr_bin_next ^ (wr_ptr_bin_next >> 1);

    // Invert the two most significant Gray pointer bits
    assign rd_ptr_gray_compare = {
        ~rd_ptr_gray_sync[PTR_WIDTH-1:PTR_WIDTH-2],
         rd_ptr_gray_sync[PTR_WIDTH-3:0]
    };

    // Register FULL status
    always_ff @(posedge wr_clk or negedge wr_rst_n) begin
        if (!wr_rst_n)
            full_next <= 1'b0;
        else
            full_next <= (wr_ptr_gray_next == rd_ptr_gray_compare);
    end

endmodule
