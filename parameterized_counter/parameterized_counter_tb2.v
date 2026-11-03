`timescale 1ns/1ps
module parameterized_counter_tb2;
    parameter WIDTH = 4;
    parameter MAX = 20;

    reg clk, rst, en;
    wire tc;
    wire [WIDTH-1:0] count;
    integer errors = 0, i, expected = 0;

    parameterized_counter #(.WIDTH(WIDTH), .MAX(MAX)) dut (
        .clk(clk),
        .rst(rst),
        .en(en),
        .tc(tc),
        .count(count)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("parameterized_counter_tb.vcd");
        $dumpvars(0, parameterized_counter_tb2);

        rst = 1'b1; en = 1'b0;
        repeat (2) @(posedge clk);
        #5;
        rst = 1'b0;

        for(i=0; i<2000; i = i+1) begin 
            @(negedge clk); en = $random; #1;
            if (tc !== (en && (expected == MAX))) begin
                errors = errors + 1;
                $display("FAIL tc isn't the right value t = %0t tc = %0d count = %0d expected = %0d en = %0d", $time, tc, count, expected, en);
            end 
            
            if (count !== expected) begin
                errors = errors + 1;
                $display("FAIL count isn't counting right t = %0t tc = %0d count = %0d expected = %0d en = %0d", $time, tc, count, expected, en);
            end
            @(posedge clk); #1;
            if (en && (expected == MAX)) expected = 0;
            else if (en) expected = expected + 1;
            else expected = expected;
        end
        $display("The total amount of errors: %0d", errors);
        $finish;
    end
endmodule