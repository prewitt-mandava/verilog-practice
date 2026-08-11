// reg8.v - 8-bit register with enable and asynchronous active-low reset
//
// Ports:
//   clk    : rising-edge triggered
//   rst_n  : asynchronous, active low. Clears q to 0 immediately,
//            without waiting for a clock edge.
//   en     : when high, load d on the rising edge. When low, hold q.
//   d[7:0] : data in
//   q[7:0] : data out
//
// Reset has priority over enable: if rst_n is low, q clears regardless of en.
//
// Reset is asynchronous so the register reaches a known state at power-up,
// before the clock source is guaranteed to be running. A synchronous reset
// would do nothing until the first clock edge arrives.
//
// The absent else in the always block is deliberate. In a clocked block,
// no assignment means the flop holds its previous value, which is the
// intended hold behavior when en is low.

module reg8 (
    input en, 
    input rst_n,
    input clk,
    input [7:0] d,
    output reg [7:0] q
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) q <= 8'b0;
        else begin
            if (en) q <= d;
        end
    end
endmodule