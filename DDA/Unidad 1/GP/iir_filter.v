module iir_filter #(
    parameter X_W    = 8,
    parameter Y_W    = 14,
    parameter Y_FRAC = 2
)(
    input  wire                      clk,
    input  wire                      i_rst_n,
    input  wire signed [X_W-1:0]     i_x,
    output reg  signed [Y_W-1:0]     o_y_q
);

    localparam SUM_W = Y_W + 4;

    reg signed [X_W-1:0] x_d1;
    reg signed [X_W-1:0] x_d2;
    reg signed [X_W-1:0] x_d3;

    reg signed [Y_W-1:0] y_d1_q;
    reg signed [Y_W-1:0] y_d2_q;

    wire signed [Y_W-1:0] x0_q;
    wire signed [Y_W-1:0] x1_q;
    wire signed [Y_W-1:0] x2_q;
    wire signed [Y_W-1:0] x3_q;

    wire signed [Y_W-1:0] y_d1_half_q;
    wire signed [Y_W-1:0] y_d2_quarter_q;

    wire signed [SUM_W-1:0] sum_full;
    wire signed [Y_W-1:0]   y_next_q;

    assign x0_q = {{(Y_W-X_W){i_x[X_W-1]}},  i_x}  <<< Y_FRAC;
    assign x1_q = {{(Y_W-X_W){x_d1[X_W-1]}}, x_d1} <<< Y_FRAC;
    assign x2_q = {{(Y_W-X_W){x_d2[X_W-1]}}, x_d2} <<< Y_FRAC;
    assign x3_q = {{(Y_W-X_W){x_d3[X_W-1]}}, x_d3} <<< Y_FRAC;

    assign y_d1_half_q    = y_d1_q >>> 1;
    assign y_d2_quarter_q = y_d2_q >>> 2;

    assign sum_full =
        {{(SUM_W-Y_W){x0_q[Y_W-1]}}, x0_q} -
        {{(SUM_W-Y_W){x1_q[Y_W-1]}}, x1_q} +
        {{(SUM_W-Y_W){x2_q[Y_W-1]}}, x2_q} +
        {{(SUM_W-Y_W){x3_q[Y_W-1]}}, x3_q} +
        {{(SUM_W-Y_W){y_d1_half_q[Y_W-1]}}, y_d1_half_q} +
        {{(SUM_W-Y_W){y_d2_quarter_q[Y_W-1]}}, y_d2_quarter_q};

    assign y_next_q = sum_full[Y_W-1:0];

    always @(posedge clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            x_d1   <= {X_W{1'b0}};
            x_d2   <= {X_W{1'b0}};
            x_d3   <= {X_W{1'b0}};

            y_d1_q <= {Y_W{1'b0}};
            y_d2_q <= {Y_W{1'b0}};

            o_y_q  <= {Y_W{1'b0}};
        end else begin
            o_y_q <= y_next_q;

            x_d1 <= i_x;
            x_d2 <= x_d1;
            x_d3 <= x_d2;

            y_d1_q <= y_next_q;
            y_d2_q <= y_d1_q;
        end
    end

endmodule