
`timescale 1ns/1ps
module read_pointer #(
    parameter int ADDR_WIDTH = 5,
    parameter int PTR_WIDTH  = ADDR_WIDTH + 1
) (
    input  logic                  rd_clk,
    input  logic                  rd_rst_n,
    input  logic                  rd_en,
    input  logic                  empty,
    output logic [PTR_WIDTH-1:0]  rd_ptr_bin,
    output logic [PTR_WIDTH-1:0]  rd_ptr_gray
);

    always_ff @(posedge rd_clk or negedge rd_rst_n) begin
        if (!rd_rst_n)
            rd_ptr_bin <= '0;
        else if (rd_en && !empty)
            rd_ptr_bin <= rd_ptr_bin + 1'b1;
    end

    always_comb begin
        rd_ptr_gray = rd_ptr_bin ^ (rd_ptr_bin >> 1);
    end

endmodule