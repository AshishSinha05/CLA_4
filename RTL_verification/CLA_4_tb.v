
`include "CLA_4.v"

module CLA_4_tb();

    reg [3:0] in_1;
    reg [3:0] in_2;
    reg cin;
    reg clk;
    reg rst;

    wire [3:0] sum;
    wire cout;

    CLA_4 dut (
        .in_1(in_1),
        .in_2(in_2),
        .cin (cin),
        .clk (clk),
        .rst (rst),
        .sum (sum),
        .cout(cout)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("CLA_4.vcd");
        $dumpvars(0, CLA_4_tb);
    end

    initial begin
        // Reset
        in_1 = 4'd0; in_2 = 4'd0; cin = 1'b0; rst = 1'b1;
        #20;
        rst = 1'b0;

        // 0 + 0 + 0 = 0
        in_1 = 4'd0;  in_2 = 4'd0;  cin = 1'b0;  #20; #1;
        if ({cout, sum} !== 5'd0)
            $display("FAIL: 0 + 0 + 0 | Expected = 00000, Got = %b%b", cout, sum);
        else
            $display("PASS: 0 + 0 + 0 | Result = %b%b", cout, sum);

        // 1 + 1 + 0 = 2
        in_1 = 4'd1;  in_2 = 4'd1;  cin = 1'b0;  #20; #1;
        if ({cout, sum} !== 5'd2)
            $display("FAIL: 1 + 1 + 0 | Expected = 00010, Got = %b%b", cout, sum);
        else
            $display("PASS: 1 + 1 + 0 | Result = %b%b", cout, sum);

        // 3 + 4 + 0 = 7
        in_1 = 4'd3;  in_2 = 4'd4;  cin = 1'b0;  #20; #1;
        if ({cout, sum} !== 5'd7)
            $display("FAIL: 3 + 4 + 0 | Expected = 00111, Got = %b%b", cout, sum);
        else
            $display("PASS: 3 + 4 + 0 | Result = %b%b", cout, sum);

        // 5 + 5 + 1 = 11
        in_1 = 4'd5;  in_2 = 4'd5;  cin = 1'b1;  #20; #1;
        if ({cout, sum} !== 5'd11)
            $display("FAIL: 5 + 5 + 1 | Expected = 01011, Got = %b%b", cout, sum);
        else
            $display("PASS: 5 + 5 + 1 | Result = %b%b", cout, sum);

        // 7 + 8 + 0 = 15
        in_1 = 4'd7;  in_2 = 4'd8;  cin = 1'b0;  #20; #1;
        if ({cout, sum} !== 5'd15)
            $display("FAIL: 7 + 8 + 0 | Expected = 01111, Got = %b%b", cout, sum);
        else
            $display("PASS: 7 + 8 + 0 | Result = %b%b", cout, sum);

        // 7 + 8 + 1 = 16
        in_1 = 4'd7;  in_2 = 4'd8;  cin = 1'b1;  #20; #1;
        if ({cout, sum} !== 5'd16)
            $display("FAIL: 7 + 8 + 1 | Expected = 10000, Got = %b%b", cout, sum);
        else
            $display("PASS: 7 + 8 + 1 | Result = %b%b", cout, sum);

        // 9 + 6 + 1 = 16
        in_1 = 4'd9;  in_2 = 4'd6;  cin = 1'b1;  #20; #1;
        if ({cout, sum} !== 5'd16)
            $display("FAIL: 9 + 6 + 1 | Expected = 10000, Got = %b%b", cout, sum);
        else
            $display("PASS: 9 + 6 + 1 | Result = %b%b", cout, sum);

        // 10 + 12 + 0 = 22
        in_1 = 4'd10; in_2 = 4'd12; cin = 1'b0;  #20; #1;
        if ({cout, sum} !== 5'd22)
            $display("FAIL: 10 + 12 + 0 | Expected = 10110, Got = %b%b", cout, sum);
        else
            $display("PASS: 10 + 12 + 0 | Result = %b%b", cout, sum);

        // 15 + 0 + 1 = 16
        in_1 = 4'd15; in_2 = 4'd0;  cin = 1'b1;  #20; #1;
        if ({cout, sum} !== 5'd16)
            $display("FAIL: 15 + 0 + 1 | Expected = 10000, Got = %b%b", cout, sum);
        else
            $display("PASS: 15 + 0 + 1 | Result = %b%b", cout, sum);

        // 15 + 15 + 0 = 30
        in_1 = 4'd15; in_2 = 4'd15; cin = 1'b0;  #20; #1;
        if ({cout, sum} !== 5'd30)
            $display("FAIL: 15 + 15 + 0 | Expected = 11110, Got = %b%b", cout, sum);
        else
            $display("PASS: 15 + 15 + 0 | Result = %b%b", cout, sum);

        // 15 + 15 + 1 = 31
        in_1 = 4'd15; in_2 = 4'd15; cin = 1'b1;  #20; #1;
        if ({cout, sum} !== 5'd31)
            $display("FAIL: 15 + 15 + 1 | Expected = 11111, Got = %b%b", cout, sum);
        else
            $display("PASS: 15 + 15 + 1 | Result = %b%b", cout, sum);

        // Reset in the middle of operation: outputs should clear
        rst = 1'b1;  #10; #1;
        if ({cout, sum} !== 5'b00000)
            $display("FAIL: Reset | Expected = 00000, Got = %b%b", cout, sum);
        else
            $display("PASS: Reset | Outputs cleared");

        rst = 1'b0;  #10;

        $display("--------------------------------");
        $display("Testbench execution completed.");
        $finish;
    end

endmodule
