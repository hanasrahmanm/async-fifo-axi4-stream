`timescale 1ns/1ps
module fifo_memory #(
    parameter DATA_WIDTH = 16,
    parameter DEPTH      = 32,
    parameter ADDR_WIDTH = $clog2(DEPTH)
)(
    // Write clock domain
    input  logic                  wr_clk,
    input  logic                  wr_en,
    input  logic [ADDR_WIDTH-1:0] wr_addr,
    input  logic [DATA_WIDTH-1:0] wr_data,
    input  logic                  wr_last,

    // Read clock domain
    input  logic                  rd_clk,
    input  logic                  rd_rst_n,
    input  logic                  rd_en,
    input  logic [ADDR_WIDTH-1:0] rd_addr,
    output logic [DATA_WIDTH-1:0] rd_data,
    output logic                  rd_last
);

    // Each memory location stores:
    // {TLAST, TDATA}
    logic [DATA_WIDTH:0] memory [0:DEPTH-1];

    // Write operation: write clock domain
    always_ff @(posedge wr_clk) begin
        if (wr_en) begin
            memory[wr_addr] <= {wr_last, wr_data};
        end
    end

    // Read operation: read clock domain
    always_ff @(posedge rd_clk or negedge rd_rst_n) begin
        if (!rd_rst_n) begin
            rd_data <= '0;
            rd_last <= 1'b0;
        end
        else if (rd_en) begin
            rd_data <= memory[rd_addr][DATA_WIDTH-1:0];
            rd_last <= memory[rd_addr][DATA_WIDTH];
        end
    end

endmodule
