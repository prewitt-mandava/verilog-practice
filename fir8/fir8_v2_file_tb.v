`timescale 1ns/1ps

module fir8_v2_file_tb;
    reg clk, rst_n, en;
    reg signed [7:0] x_in;
    wire signed [18:0] out;
    integer fin, fout;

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
        fin = $fopen("samples.txt", "r");
        fout = $fopen("output.txt", "w");

        rst_n = 1'b0; en = 1'b0; x_in = 8'sd0;
        repeat (2) @(posedge clk);
        @(negedge clk); rst_n = 1'b1;

        while ($fscanf(fin, "%d %d", en, x_in) == 2) begin
            @(posedge clk);
            #1 $fdisplay(fout, "%0d", out);
            @(negedge clk);
        end

        $fclose(fin);
        $fclose(fout);
        $finish;
    end
endmodule
