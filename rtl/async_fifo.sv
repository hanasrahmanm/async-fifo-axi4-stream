`timescale 1ns/1ps
module async_fifo #(
    parameter int DATA_WIDTH = 16,
    parameter int FIFO_DEPTH = 32,
    parameter int ADDR_WIDTH = $clog2(FIFO_DEPTH),
    parameter int PTR_WIDTH  = ADDR_WIDTH + 1
)(
    // Write interface
    input  logic                  wr_clk,
    input  logic                  wr_rst_n,
    input  logic                  wr_en,
    input  logic [DATA_WIDTH-1:0] wr_data,
    input  logic                  wr_last,
    output logic                  full,

    // Read interface
    input  logic                  rd_clk,
    input  logic                  rd_rst_n,
    input  logic                  rd_en,
    output logic [DATA_WIDTH-1:0] rd_data,
    output logic                  rd_last,
    output logic                  empty
);

    // --------------------------------
    // Internal pointer signals
    // --------------------------------

    logic [PTR_WIDTH-1:0] wr_ptr_bin;
    logic [PTR_WIDTH-1:0] wr_ptr_gray;

    logic [PTR_WIDTH-1:0] rd_ptr_bin;
    logic [PTR_WIDTH-1:0] rd_ptr_gray;

    logic [PTR_WIDTH-1:0] wr_ptr_gray_sync;
    logic [PTR_WIDTH-1:0] rd_ptr_gray_sync;

    logic [ADDR_WIDTH-1:0] wr_addr;
    logic [ADDR_WIDTH-1:0] rd_addr;


    // --------------------------------
    // Write and read addresses
    // --------------------------------

    assign wr_addr = wr_ptr_bin[ADDR_WIDTH-1:0];
    assign rd_addr = rd_ptr_bin[ADDR_WIDTH-1:0];


    // --------------------------------
    // Write pointer
    // --------------------------------

    write_pointer #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .PTR_WIDTH(PTR_WIDTH)
    ) write_pointer_inst (
        .wr_clk(wr_clk),
        .wr_rst_n(wr_rst_n),
        .wr_en(wr_en),
        .full(full),
        .wr_ptr_bin(wr_ptr_bin),
        .wr_ptr_gray(wr_ptr_gray)
    );


    // --------------------------------
    // Read pointer
    // --------------------------------

    read_pointer #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .PTR_WIDTH(PTR_WIDTH)
    ) read_pointer_inst (
        .rd_clk(rd_clk),
        .rd_rst_n(rd_rst_n),
        .rd_en(rd_en),
        .empty(empty),
        .rd_ptr_bin(rd_ptr_bin),
        .rd_ptr_gray(rd_ptr_gray)
    );


    // --------------------------------
    // Write-to-read synchronizer
    // --------------------------------

    sync_w2r #(
        .PTR_WIDTH(PTR_WIDTH)
    ) sync_w2r_inst (
        .rd_clk(rd_clk),
        .rd_rst_n(rd_rst_n),
        .wr_ptr_gray(wr_ptr_gray),
        .wr_ptr_gray_sync(wr_ptr_gray_sync)
    );


    // --------------------------------
    // Read-to-write synchronizer
    // --------------------------------

    sync_r2w #(
        .PTR_WIDTH(PTR_WIDTH)
    ) sync_r2w_inst (
        .wclk(wr_clk),
        .rst_n(wr_rst_n),
        .rptr_gray(rd_ptr_gray),
        .rptr_gray_sync(rd_ptr_gray_sync)
    );


    // --------------------------------
    // FIFO FULL detection
    // --------------------------------

    fifo_full #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .PTR_WIDTH(PTR_WIDTH)
    ) fifo_full_inst (
        .wr_clk(wr_clk),
        .wr_rst_n(wr_rst_n),
        .wr_en(wr_en),
        .full(full),
        .wr_ptr_bin(wr_ptr_bin),
        .rd_ptr_gray_sync(rd_ptr_gray_sync),
        .full_next(full)
    );


    // --------------------------------
    // FIFO EMPTY detection
    // --------------------------------

    fifo_empty #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .PTR_WIDTH(PTR_WIDTH)
    ) fifo_empty_inst (
        .rd_clk(rd_clk),
        .rd_rst_n(rd_rst_n),
        .rd_en(rd_en),
        .empty(empty),
        .rd_ptr_bin(rd_ptr_bin),
        .wr_ptr_gray_sync(wr_ptr_gray_sync),
        .empty_next(empty)
    );


    // --------------------------------
    // FIFO memory
    // --------------------------------

    fifo_memory #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(FIFO_DEPTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) fifo_memory_inst (
        .wr_clk(wr_clk),
        .wr_en(wr_en && !full),
        .wr_addr(wr_addr),
        .wr_data(wr_data),
        .wr_last(wr_last),

        .rd_clk(rd_clk),
        .rd_rst_n(rd_rst_n),
        .rd_en(rd_en && !empty),
        .rd_addr(rd_addr),
        .rd_data(rd_data),
        .rd_last(rd_last)
    );

endmodule

