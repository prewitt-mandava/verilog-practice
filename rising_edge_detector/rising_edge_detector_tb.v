`timescale 1ns/1ps

module rising_edge_detector_tb;
    reg clk, rst, in;
    wire pulse;

    rising_edge_detector dut (
        .clk(clk),
        .rst(rst),
        .in(in),
        .pulse(pulse)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("rising_edge_detector_tb.vcd");
        $dumpvars(0, rising_edge_detector_tb);


        in = 1'b1; rst = 1'b1; 
        #10;
        rst = 1'b0;
        repeat(10) @(posedge clk);
        in = 1'b0;
        #20;
        in = 1'b1;
        #30;
        in = 1'b0;
        #10;
        in = 1'b1;
        #10;
        in = 1'b0;
        #10;
        in = 1'b1;
        #20;
        in = 1'b0;
        #10;
        $finish;
    end
endmodule