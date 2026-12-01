
module CLA_4(
    input  [3:0] in_1,
    input  [3:0] in_2,
    input        cin,
    input        clk,
    input        rst,
    output reg [3:0] sum,
    output reg       cout
);

    reg [3:0] in_1_reg;
    reg [3:0] in_2_reg;
    reg       cin_reg;

    wire [3:0] g;
    wire [3:0] p;
    wire [3:0] t;

    wire g10, p10;
    wire g32, p32;

    wire c1, c2, c3, c4;

    wire [3:0] s_comb;

    always @(posedge clk) begin
        if (rst) begin
            in_1_reg   <= 4'b0000;
            in_2_reg   <= 4'b0000;
            cin_reg <= 1'b0;
        end
        else begin
            in_1_reg   <= in_1;
            in_2_reg   <= in_2;
            cin_reg <= cin;
        end
    end

    assign g = in_1_reg & in_2_reg;
    assign p = in_1_reg ^ in_2_reg;
    assign t = in_1_reg | in_2_reg;

    assign g10 = g[1] | (t[1] & g[0]);
    assign p10 = t[1] & t[0];

    assign g32 = g[3] | (t[3] & g[2]);
    assign p32 = t[3] & t[2];

    assign c1 = g[0] | (t[0] & cin_reg);
    assign c2 = g10  | (p10  & cin_reg);
    assign c3 = g[2] | (t[2] & c2);
    assign c4 = g32  | (p32  & c2);

    assign s_comb = p ^ {c3, c2, c1, cin_reg};

    always @(posedge clk) begin
        if (rst) begin
            sum  <= 4'b0000;
            cout <= 1'b0;
        end
        else begin
            sum  <= s_comb;
            cout <= c4;
        end
    end

endmodule
