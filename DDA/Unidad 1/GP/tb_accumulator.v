`timescale 1ns/1ps

module tb_accumulator;

    reg         clk;
    reg         i_rst_n;
    reg  [2:0]  i_data1;
    reg  [2:0]  i_data2;
    reg  [1:0]  i_sel;

    wire [5:0]  o_data;
    wire        o_overflow;

    integer k;

    accumulator dut (
        .clk        (clk),
        .i_rst_n    (i_rst_n),
        .i_data1    (i_data1),
        .i_data2    (i_data2),
        .i_sel      (i_sel),
        .o_data     (o_data),
        .o_overflow (o_overflow)
    );

    always #5 clk = ~clk;

    initial begin
        clk     = 1'b0;
        i_rst_n = 1'b1;
        i_data1 = 3'd0;
        i_data2 = 3'd0;
        i_sel   = 2'b11;

        $display("Simulation started");

        // Active-low asynchronous reset
        #2;
        i_rst_n = 1'b0;
        #10;
        i_rst_n = 1'b1;

        $display("Reset released. o_data = %0d", o_data);

        // Test i_sel = 00: selects i_data2
        @(negedge clk);
        i_sel   = 2'b00;
        i_data1 = 3'd1;
        i_data2 = 3'd3;

        @(posedge clk);
        #1;
        $display("sel=00, adding i_data2=3 -> o_data=%0d overflow=%b", o_data, o_overflow);

        // Test i_sel = 10: selects i_data1
        @(negedge clk);
        i_sel   = 2'b10;
        i_data1 = 3'd4;
        i_data2 = 3'd2;

        @(posedge clk);
        #1;
        $display("sel=10, adding i_data1=4 -> o_data=%0d overflow=%b", o_data, o_overflow);

        // Test i_sel = 01: selects i_data1 + i_data2
        @(negedge clk);
        i_sel   = 2'b01;
        i_data1 = 3'd2;
        i_data2 = 3'd5;

        @(posedge clk);
        #1;
        $display("sel=01, adding i_data1+i_data2=7 -> o_data=%0d overflow=%b", o_data, o_overflow);

        // Test i_sel = 11: selects zero
        @(negedge clk);
        i_sel   = 2'b11;
        i_data1 = 3'd7;
        i_data2 = 3'd7;

        @(posedge clk);
        #1;
        $display("sel=11, adding zero -> o_data=%0d overflow=%b", o_data, o_overflow);

        // Reset again before overflow test
        @(negedge clk);
        i_rst_n = 1'b0;
        #10;
        i_rst_n = 1'b1;

        $display("Overflow test");
        $display("Case: i_sel=01, i_data1=1, i_data2=1");
        $display("The accumulator adds 2 each clock cycle");

        @(negedge clk);
        i_sel   = 2'b01;
        i_data1 = 3'd1;
        i_data2 = 3'd1;

        for (k = 1; k <= 32; k = k + 1) begin
            @(negedge clk);
            $display("before edge %0d: o_data=%0d overflow=%b", k, o_data, o_overflow);

            @(posedge clk);
            #1;
            $display("after  edge %0d: o_data=%0d overflow=%b", k, o_data, o_overflow);
        end

        $display("Simulation finished");
        $finish;
    end

endmodule