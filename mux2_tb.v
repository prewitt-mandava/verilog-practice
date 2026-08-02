`timescale 1ns/1ps

module mux2_tb;
    reg  a, b, sel;
    wire y;

    // Instantiate the mux
    mux2 dut (
        .a(a),
        .b(b),
        .sel(sel),
        .y(y)
    );

    // Sets up the waveform dump file.
    initial begin
        $dumpfile("mux2.vcd");
        $dumpvars(0, mux2_tb);
    end

    // Drives the inputs over time.
    initial begin
        // At time 0
        a = 0; b = 0; sel = 0;
        #10;                 // wait 10 ns

        a = 1; b = 0; sel = 0;  // sel=0 -> y should follow a -> y=1
        #10;

        a = 0; b = 1; sel = 0;  // sel=0 -> y follows a -> y=0
        #10;

        a = 0; b = 1; sel = 1;  // sel=1 -> y follows b -> y=1
        #10;

        a = 1; b = 0; sel = 1;  // sel=1 -> y follows b -> y=0
        #10;

        $display("Test finished.");
        $finish;             // end the simulation
    end

endmodule