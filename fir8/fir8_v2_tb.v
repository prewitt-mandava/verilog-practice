`timescale 1ns/1ps

module fir8_v2_tb;
    reg clk, rst_n, en;
    reg signed [7:0] x_in;
    wire signed [18:0] out;
    integer i;

    fir8_v2 dut(
        .en(en),
        .rst_n(rst_n),
        .clk(clk),
        .x_in(x_in),
        .out(out)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("fir8_v2_tb.vcd");
        $dumpvars(0, fir8_v2_tb);

        rst_n = 1'b0; en = 1'b0; x_in = 8'sd0;
        repeat (2) @(posedge clk);

        @(negedge clk); rst_n = 1'b1; en = 1'b1;

        @(negedge clk); x_in = 8'sd1;
        @(posedge clk); #1 $display("t=%0t     cycle=%0d      out=%0d", $time, 0, out);
        @(negedge clk); x_in = 8'sd0;
        for (i = 1; i < 16; i = i + 1) begin
            @(posedge clk);
            #1 $display("t=%0t     cycle=%0d      out=%0d", $time, i, out);
        end
        $finish;
    end
endmodule