
`timescale 1ns/1ps

`include "SIMD_8_BIT_ADDER.v"

module SIMD_8_BIT_ADDER_tb();

    reg [7:0] in_1;
    reg [7:0] in_2;
    reg mode;
    reg cin;
    reg clk;
    reg rst;

    wire [7:0] sum;
    wire cout;
    wire cout_lower;

    SIMD_8_BIT_ADDER dut (
        .in_1(in_1),
        .in_2(in_2),
        .mode(mode),
        .cin(cin),
        .clk(clk),
        .rst(rst),
        .sum(sum),
        .cout(cout),
        .cout_lower(cout_lower)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("SIMD_8_BIT_ADDER.vcd");
        $dumpvars(0, SIMD_8_BIT_ADDER_tb);
    end

    initial begin

        in_1 = 8'd0; in_2 = 8'd0;
        mode = 1'b0; cin = 1'b0; rst = 1'b1;
        #20;
        rst = 1'b0;

        // 10 + 20 + 0 = 30 (8-bit mode)
        in_1 = 8'd10; in_2 = 8'd20;
        mode = 1'b0; cin = 1'b0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        if ({cout, sum} !== 9'd30)
            $display("FAIL: 10 + 20 | Expected = 000011110, Got = %b%b", cout, sum);
        else
            $display("PASS: 10 + 20 | Result = %b%b", cout, sum);

        // 100 + 50 + 1 = 151 (8-bit mode)
        in_1 = 8'd100; in_2 = 8'd50;
        mode = 1'b0; cin = 1'b1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        if ({cout, sum} !== 9'd151)
            $display("FAIL: 100 + 50 + 1 | Expected = 010010111, Got = %b%b", cout, sum);
        else
            $display("PASS: 100 + 50 + 1 | Result = %b%b", cout, sum);

        // 255 + 1 + 0 = 256 (8-bit mode)
        in_1 = 8'd255; in_2 = 8'd1;
        mode = 1'b0; cin = 1'b0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        if ({cout, sum} !== 9'd256)
            $display("FAIL: 255 + 1 | Expected = 100000000, Got = %b%b", cout, sum);
        else
            $display("PASS: 255 + 1 | Result = %b%b", cout, sum);

        // 255 + 255 + 1 = 511 (8-bit mode)
        in_1 = 8'd255; in_2 = 8'd255;
        mode = 1'b0; cin = 1'b1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        if ({cout, sum} !== 9'd511)
            $display("FAIL: 255 + 255 + 1 | Expected = 111111111, Got = %b%b", cout, sum);
        else
            $display("PASS: 255 + 255 + 1 | Result = %b%b", cout, sum);

        // 15 + 1 and 2 + 3 (SIMD mode)
        // Lower: 15 + 1 = 16 -> Sum0 = 0000, Cout0 = 1
        // Upper:  2 + 3 = 5  -> Sum1 = 0101, Cout1 = 0
        in_1 = 8'b00101111; in_2 = 8'b00110001;
        mode = 1'b1; cin = 1'b0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        if ({cout_lower, cout, sum} !== 10'b1001010000)
            $display("FAIL: SIMD 15+1, 2+3 | Expected = 1001010000, Got = %b%b%b", cout_lower, cout, sum);
        else
            $display("PASS: SIMD 15+1, 2+3 | Result = %b%b%b", cout_lower, cout, sum);

        // 7 + 8 and 9 + 6 (SIMD mode)
        // Lower: 7 + 8 = 15
        // Upper: 9 + 6 = 15
        in_1 = 8'b10010111; in_2 = 8'b01101000;
        mode = 1'b1; cin = 1'b0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        if ({cout_lower, cout, sum} !== 10'b0011111111)
            $display("FAIL: SIMD 7+8, 9+6 | Expected = 0011111111, Got = %b%b%b", cout_lower, cout, sum);
        else
            $display("PASS: SIMD 7+8, 9+6 | Result = %b%b%b", cout_lower, cout, sum);

        // 15 + 15 and 15 + 15 (SIMD mode)
        // Both lanes generate carry
        in_1 = 8'b11111111; in_2 = 8'b11111111;
        mode = 1'b1; cin = 1'b0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        if ({cout_lower, cout, sum} !== 10'b1111101110)
            $display("FAIL: SIMD 15+15, 15+15 | Expected = 1111101110, Got = %b%b%b", cout_lower, cout, sum);
        else
            $display("PASS: SIMD 15+15, 15+15 | Result = %b%b%b", cout_lower, cout, sum);

        // 15 + 0 + 1 and 0 + 0 (SIMD mode)
        in_1 = 8'b00001111; in_2 = 8'b00000000;
        mode = 1'b1; cin = 1'b1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        if ({cout_lower, cout, sum} !== 10'b1000000000)
            $display("FAIL: SIMD 15+0+1, 0+0 | Expected = 1000000000, Got = %b%b%b", cout_lower, cout, sum);
        else
            $display("PASS: SIMD 15+0+1, 0+0 | Result = %b%b%b", cout_lower, cout, sum);

        // Reset in the middle of operation
        rst = 1'b1; #10; #1;
        if ({cout_lower, cout, sum} !== 10'b0000000000)
            $display("FAIL: Reset | Expected = 0000000000, Got = %b%b%b", cout_lower, cout, sum);
        else
            $display("PASS: Reset | Outputs cleared");

        rst = 1'b0; #10;

        $display("--------------------------------");
        $display("Testbench execution completed.");
        $finish;

    end

endmodule
