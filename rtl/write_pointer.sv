`timescale 1ns/1ps
module write_pointer #(
    parameter int ADDR_WIDTH = 5,
    parameter int PTR_WIDTH  = ADDR_WIDTH + 1
) (
    input  logic                  wr_clk,
    input  logic                  wr_rst_n,
    input  logic                  wr_en,
    input  logic                  full,
    output logic [PTR_WIDTH-1:0]  wr_ptr_bin,
    output logic [PTR_WIDTH-1:0]  wr_ptr_gray
);

    always_ff @(posedge wr_clk or negedge wr_rst_n) begin
        if (!wr_rst_n)
            wr_ptr_bin <= '0;
        else if (wr_en && !full)
            wr_ptr_bin <= wr_ptr_bin + 1'b1;
    end

    always_comb begin
        wr_ptr_gray = wr_ptr_bin ^ (wr_ptr_bin >> 1);
    end

endmodule
