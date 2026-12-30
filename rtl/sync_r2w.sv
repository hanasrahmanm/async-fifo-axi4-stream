`timescale 1ns/1ps
module sync_r2w #(
    parameter int PTR_WIDTH = 6
)(
    input  logic                 wclk,
    input  logic                 rst_n,
    input  logic [PTR_WIDTH-1:0] rptr_gray,
    output logic [PTR_WIDTH-1:0] rptr_gray_sync
);

    logic [PTR_WIDTH-1:0] sync_stage1;
    logic [PTR_WIDTH-1:0] sync_stage2;

    // Two-flip-flop synchronizer
    always_ff @(posedge wclk or negedge rst_n) begin
        if (!rst_n) begin
            sync_stage1 <= '0;
            sync_stage2 <= '0;
        end
        else begin
            sync_stage1 <= rptr_gray;
            sync_stage2 <= sync_stage1;
        end
    end

    assign rptr_gray_sync = sync_stage2;

endmodule
