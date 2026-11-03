`timescale 1ns/1ps

module parameterized_counter_tb ; 
    parameter WIDTH = 4;
    parameter MAX = 9;

    reg clk, rst, en;
    wire tc;
    wire [WIDTH-1:0] count;

    parameterized_counter #(.WIDTH(4), .MAX(9)) dut (
        .clk(clk),
        .rst(rst),
        .en(en),
        .tc(tc), 
        .count(count)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile ("parameterized_counter_tb.vcd");
        $dumpvars (0, parameterized_counter_tb);
        rst = 1'b1; 
        repeat(2) @(posedge clk);
        rst = 1'b0;
        #5;
        en = 1'b1;
        repeat(2) @(posedge clk);
        en = 1'b0;
        repeat(3) @(posedge clk);
        #5;
        en = 1'b1;
        #10;
        en = 1'b0;
        #10;
        en = 1'b1;
        repeat(10) @(posedge clk);
        #5;
        en = 1'b0;

        $finish;
    end
endmodule