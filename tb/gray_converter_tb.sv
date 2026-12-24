
`timescale 1ns/1ps

module gray_converter_tb;

    parameter int WIDTH = 5;

    logic [WIDTH-1:0] binary_in;
    logic [WIDTH-1:0] gray_out;
    logic [WIDTH-1:0] expected_gray;

    integer errors = 0;

    gray_converter #(
        .WIDTH(WIDTH)
    ) dut (
        .binary_in(binary_in),
        .gray_out(gray_out)
    );

    // Independent reference: binary-to-Gray conversion
    function automatic logic [WIDTH-1:0]
        reference_gray(input logic [WIDTH-1:0] binary);
        reference_gray[WIDTH-1] = binary[WIDTH-1];

        for (int j = WIDTH-2; j >= 0; j--)
            reference_gray[j] = binary[j+1] ^ binary[j];
    endfunction

    initial begin
        $dumpfile("sim/gray_converter.vcd");
        $dumpvars(0, gray_converter_tb);

        $display("Binary | Expected Gray | Actual Gray | Result");

        for (int i = 0; i < (1 << WIDTH); i++) begin
            binary_in = i;
            expected_gray = reference_gray(binary_in);
            #10;

            if (gray_out !== expected_gray) begin
                errors++;
                $display("%b | %b | %b | FAIL",
                         binary_in, expected_gray, gray_out);
            end
            else begin
                $display("%b | %b | %b | PASS",
                         binary_in, expected_gray, gray_out);
            end
        end

        $display("--------------------------------");
        $display("Total tests: %0d", (1 << WIDTH));
        $display("Errors: %0d", errors);

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("TESTS FAILED");

        $finish;
    end

endmodule
