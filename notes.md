# Session 1 — 2026/06/30

## HDLBits — Getting Started, Basics
### step_one
Output a constant 1.
```verilog
module top_module( output one );
    assign one = 1;
endmodule
```

### zero
Output a constant 0.
```verilog
module top_module(
    output zero
);
    assign zero = 0;
endmodule
```

### wire
One input, one output, behaves like a wire.
```verilog
module top_module( input in, output out );
    assign out = in;
endmodule
```

### wire4
3 inputs, 4 outputs with specific connections (a->w, b->x, b->y, c->z).
Used concatenation operator to do it in one line.
```verilog
module top_module(
    input a,b,c,
    output w,x,y,z );
    assign {w,x,y,z} = {a,b,b,c};
endmodule
```

# Session 2 — 2026/08/02

## Local sim loop working (mux2)
First real module + testbench, verified in GTKWave. See mux2.v / mux2_tb.v.
2:1 mux — y follows a when sel=0, follows b when sel=1. Confirmed on GTKwaveform.

## HDLBits — Basics

### notgate
NOT gate, inverts the input.
```verilog
module top_module( input in, output out );
    assign out = ~in;
endmodule
```

### andgate
AND gate.
```verilog
module top_module(
    input a,
    input b,
    output out );
    assign out = a & b;
endmodule
```

### norgate
NOR gate, OR with inverted output.
```verilog
module top_module(
    input a,
    input b,
    output out );
    assign out = ~(a | b);
endmodule
```

### xnorgate
XNOR gate, XOR with inverted output.
```verilog
module top_module(
    input a,
    input b,
    output out );
    assign out = ~(a ^ b);
endmodule
```