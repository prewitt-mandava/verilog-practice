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

---

# Session 3 — 2026/08/03

## HDLBits — Vectors, Wiring

### wire_decl
Declaring internal wires to connect gates (AND -> OR -> NOT).
One driver per wire, but a wire can fan out to multiple inputs.
```verilog
`default_nettype none
module top_module(
    input a,
    input b,
    input c,
    input d,
    output out,
    output out_n   );

    wire AND1, AND2;
    assign AND1 = a & b;
    assign AND2 = c & d;
    assign out   = AND1 | AND2;
    assign out_n = ~out;
endmodule
```

### 7458
Recreated a 7458 chip (4 ANDs, 2 ORs). Did it with named intermediate wires.
```verilog
module top_module (
    input p1a, p1b, p1c, p1d, p1e, p1f,
    output p1y,
    input p2a, p2b, p2c, p2d,
    output p2y );

    wire p1AND1, p1AND2, p2AND1, p2AND2;
    assign p1AND1 = p1a & p1b & p1c;
    assign p1AND2 = p1d & p1e & p1f;
    assign p2AND1 = p2a & p2b;
    assign p2AND2 = p2c & p2d;
    assign p1y = p1AND1 | p1AND2;
    assign p2y = p2AND1 | p2AND2;
endmodule
```

### vector0
Output whole vector and split into individual bits via part-select.
```verilog
module top_module (
    input wire [2:0] vec,
    output wire [2:0] outv,
    output wire o2,
    output wire o1,
    output wire o0  );

    assign outv = vec;
    assign o0 = vec[0];
    assign o1 = vec[1];
    assign o2 = vec[2];
endmodule
```

### vector1
Split a 16-bit half-word into upper/lower bytes.
```verilog
`default_nettype none
module top_module(
    input wire [15:0] in,
    output wire [7:0] out_hi,
    output wire [7:0] out_lo );

    assign out_hi = in[15:8];
    assign out_lo = in[7:0];
endmodule
```

### vector2
Byte-order reversal (endianness swap) by assigning slices.
```verilog
module top_module(
    input [31:0] in,
    output [31:0] out );

    assign out[31:24] = in[7:0];
    assign out[23:16] = in[15:8];
    assign out[15:8]  = in[23:16];
    assign out[7:0]   = in[31:24];
endmodule
```

### vectorgates
KEY: bitwise vs logical on vectors. Bitwise (|) is per-bit, give a N-bit result.
Logical (||) treats whole vector as true/false, gives a 1-bit result.
```verilog
module top_module(
    input [2:0] a,
    input [2:0] b,
    output [2:0] out_or_bitwise,
    output out_or_logical,
    output [5:0] out_not
);
    assign out_or_bitwise = a | b;
    assign out_or_logical = a || b;
    assign out_not = {~b, ~a};   // ~b in [5:3], ~a in [2:0]
endmodule
```

### gates4
4-input reductions. TAKEAWAY: use reduction operators, not chained &&/||.
Works at any width.
```verilog
module top_module(
    input [3:0] in,
    output out_and,
    output out_or,
    output out_xor
);
    assign out_and = &in;
    assign out_or  = |in;
    assign out_xor = ^in;
endmodule
```

### vector3
Concatenation to pack inputs, then split across outputs.
```verilog
module top_module (
    input [4:0] a, b, c, d, e, f,
    output [7:0] w, x, y, z );

    assign {w, x, y, z} = {a, b, c, d, e, f, 2'b11};
endmodule
```

### vectorr
Bit-reversal, concatenate bits in reverse (can't flip a slice's direction).
```verilog
module top_module(
    input [7:0] in,
    output [7:0] out
);
    assign out = {in[0],in[1],in[2],in[3],in[4],in[5],in[6],in[7]};
endmodule
```

### vector4
Replication for sign-extension: replicate the sign bit (MSB) 24 times.
```verilog
module top_module (
    input [7:0] in,
    output [31:0] out );

    assign out = {{24{in[7]}}, in};
endmodule
```

### vector5
Pairwise comparison via replication + concatenation, XNOR'd together.
Trickiest one — the replication pattern is the whole trick.
```verilog
module top_module (
    input a, b, c, d, e,
    output [24:0] out );

    assign out = ~{{5{a}},{5{b}},{5{c}},{5{d}},{5{e}}} ^ {5{a,b,c,d,e}};
endmodule
```