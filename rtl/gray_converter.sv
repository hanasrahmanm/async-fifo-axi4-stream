`timescale 1ns/1ps
module gray_converter #(
    parameter int WIDTH = 5
)(
    input  logic [WIDTH-1:0] binary_in,
    output logic [WIDTH-1:0] gray_out
);

    always_comb begin
        gray_out = binary_in ^ (binary_in >> 1);
    end

endmodule
