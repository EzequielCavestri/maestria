module accumulator (
    input  wire        clk,
    input  wire        i_rst_n,
    input  wire [2:0]  i_data1,
    input  wire [2:0]  i_data2,
    input  wire [1:0]  i_sel,
    output reg  [5:0]  o_data,
    output wire        o_overflow
);

    wire [3:0] data1_ext;
    wire [3:0] data2_ext;
    wire [3:0] data_sum;
    reg  [3:0] mux_out;

    wire [6:0] sum;

    assign data1_ext = {1'b0, i_data1};
    assign data2_ext = {1'b0, i_data2};

    assign data_sum = data1_ext + data2_ext;

    always @(*) begin
        case (i_sel)
            2'b00: mux_out = data2_ext;
            2'b01: mux_out = data_sum;
            2'b10: mux_out = data1_ext;
            default: mux_out = 4'b0000;
        endcase
    end

    assign sum = {1'b0, o_data} + {3'b000, mux_out};

    assign o_overflow = sum[6];

    always @(posedge clk or negedge i_rst_n) begin
        if (!i_rst_n)
            o_data <= 6'b000000;
        else
            o_data <= sum[5:0];
    end

endmodule