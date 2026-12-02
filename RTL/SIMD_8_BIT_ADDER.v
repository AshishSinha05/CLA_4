module SIMD_8_BIT_ADDER(
    input  [7:0] in_1,
    input  [7:0] in_2,
    input        mode,
    input        cin,
    input        clk,
    input        rst,
    output [7:0] sum,
    output       cout,
    output       cout_lower
);

    reg mode_reg;

    wire [3:0] sum0, sum1;
    wire cout0, cout1;

    wire [3:0] g0, t0;
    wire cin_upper;

    assign g0 = in_1[3:0] & in_2[3:0];
    assign t0 = in_1[3:0] | in_2[3:0];

    assign cin_upper = mode ? 1'b0 : (g0[3] | (t0[3] & g0[2]) | (t0[3] & t0[2] & g0[1]) | (t0[3] & t0[2] & t0[1] & g0[0]) | (t0[3] & t0[2] & t0[1] & t0[0] & cin));

    always @(posedge clk) begin
        if (rst)
            mode_reg <= 1'b0;
        else
            mode_reg <= mode;
    end

    // Lower 4-bit CLA
    CLA_4 CLA0 (
        .in_1(in_1[3:0]),
        .in_2(in_2[3:0]),
        .cin(cin),
        .clk(clk),
        .rst(rst),
        .sum(sum0),
        .cout(cout0)
    );

    // Upper 4-bit CLA
    CLA_4 CLA1 (
        .in_1(in_1[7:4]),
        .in_2(in_2[7:4]),
        .cin(cin_upper),
        .clk(clk),
        .rst(rst),
        .sum(sum1),
        .cout(cout1)
    );

    // Final outputs
    assign sum = {sum1, sum0};

    assign cout = cout1;

    assign cout_lower = mode_reg ? cout0 : 1'b0;

endmodule