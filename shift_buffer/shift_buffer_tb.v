`timescale 1ns/1ps

module shift_buffer_tb();
    reg clk, en, rst_n;
    reg [7:0] x_in;
    wire [7:0] tap0;
    wire [7:0] tap1;
    wire [7:0] tap2;
    wire [7:0] tap3;

    shift_buffer dut (
    .clk(clk),
    .en(en),
    .rst_n(rst_n),
    .x_in(x_in),
    .tap0(tap0),
    .tap1(tap1),
    .tap2(tap2),
    .tap3(tap3)
    );


    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("shift_buffer.vcd");
        $dumpvars(0, shift_buffer_tb);
    end

    initial begin
    rst_n = 1'b0; en = 1'b0; x_in = 8'h00;
    #18;
    rst_n = 1'b1;en = 1'b1; x_in = 8'hAA;
    #10;
    x_in = 8'h00;
    #40;
    en = 1'b0;
    x_in = 8'h01;
    #10;
    x_in = 8'h9f;
    #10;
    x_in = 8'h7d;
    #10;
    en = 1'b1;
    #10;
    x_in = 8'h01;
    #10;
    x_in = 8'h02;
    #10;
    x_in = 8'h03;
    #10;
    x_in = 8'h04;
    #10;
    x_in = 8'h05;
    $finish;
    end
endmodule