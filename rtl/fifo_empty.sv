`timescale 1ns/1ps
module fifo_empty #(
    parameter int ADDR_WIDTH = 5,
    parameter int PTR_WIDTH  = ADDR_WIDTH + 1
)(
    input  logic                 rd_clk,
    input  logic                 rd_rst_n,
    input  logic                 rd_en,
    input  logic                 empty,
    input  logic [PTR_WIDTH-1:0] rd_ptr_bin,
    input  logic [PTR_WIDTH-1:0] wr_ptr_gray_sync,

    output logic                 empty_next
);

    logic [PTR_WIDTH-1:0] rd_ptr_bin_next;
    logic [PTR_WIDTH-1:0] rd_ptr_gray_next;

    // Calculate next read binary pointer
    always_comb begin
        rd_ptr_bin_next = rd_ptr_bin;

        if (rd_en && !empty)
            rd_ptr_bin_next = rd_ptr_bin + 1'b1;
    end

    // Convert next binary pointer to Gray code
    assign rd_ptr_gray_next =
        rd_ptr_bin_next ^ (rd_ptr_bin_next >> 1);

    // Register EMPTY status
    always_ff @(posedge rd_clk or negedge rd_rst_n) begin
        if (!rd_rst_n)
            empty_next <= 1'b1;
        else
            empty_next <= (rd_ptr_gray_next == wr_ptr_gray_sync);
    end

endmodule
