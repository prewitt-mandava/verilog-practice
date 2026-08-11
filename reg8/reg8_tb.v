// reg8_tb.v - testbench for reg8
//
// 10ns clock. Stimulus changes on falling edges so inputs are stable
// well before the DUT samples them.
//
// Verifies, in order:
//   1. rst_n low at t=0 clears q to 0
//   2. en=0 after reset release: q holds, does not follow d
//   3. en=1 loads d on the rising edge
//   4. en=1 with a new d: q updates again
//   5. rst_n asserted at t=43, deliberately off any clock edge, to prove
//      the reset is asynchronous. A synchronous reset would not clear q
//      until t=45, so this case distinguishes the two implementations.
//   6. rst_n low with en=1: q still clears, confirming reset priority
//
// Dumps to reg8.vcd for GTKWave.
//
// Run (PowerShell):
//   iverilog -o reg8.vvp reg8.v reg8_tb.v
//   vvp reg8.vvp
//   gtkwave reg8.vcd

`timescale 1ns/1ps

module reg8_tb; 
    reg [7:0] d; 
    reg en, rst_n, clk;
    wire [7:0] q;

    reg8 dut(
        .en(en),
        .rst_n(rst_n),
        .clk(clk),
        .d(d),
        .q(q)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("reg8.vcd");
        $dumpvars(0, reg8_tb);
    end

    initial begin
        rst_n = 0; en = 0; d = 8'b00001101;
        #10;
        rst_n = 1; en = 0; d = 8'b10010010;
        #10;
        rst_n = 1; en = 1; d = 8'b10010010;
        #10;
        rst_n = 1; en = 1; d = 8'b10010111;
        #10;
        rst_n = 1; en = 0; d = 8'b11111111;
        #3;
        rst_n = 0; en = 0; d = 8'b00000000;
        #7;
        rst_n = 1; en = 1; d = 8'b10000001;
        #10;
        rst_n = 0; en = 1; d = 8'b10010011;
        #10;
        $finish;
    end
endmodule