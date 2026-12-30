
`timescale 1ns/1ps
module sync_w2r #(
    parameter int PTR_WIDTH = 6
)(
    input  logic                 rd_clk,
    input  logic                 rd_rst_n,
    input  logic [PTR_WIDTH-1:0] wr_ptr_gray,
    output logic [PTR_WIDTH-1:0] wr_ptr_gray_sync
);

    logic [PTR_WIDTH-1:0] sync_stage1;
    logic [PTR_WIDTH-1:0] sync_stage2;

    always_ff @(posedge rd_clk or negedge rd_rst_n) begin
        if (!rd_rst_n) begin
            sync_stage1 <= '0;
            sync_stage2 <= '0;
        end
        else begin
            sync_stage1 <= wr_ptr_gray;
            sync_stage2 <= sync_stage1;
        end
    end
    assign wr_ptr_gray_sync = sync_stage2;

endmodule