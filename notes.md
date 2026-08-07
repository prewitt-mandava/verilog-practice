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

---

# Session 4 — 2026/08/04

## HDLBits — Modules: Hierarchy
The subsection everything else rests on, composing designs from sub-modules.
CPU, FIR, go-kart FPGA blocks are all instantiated modules wired together.

### module
Instantiate mod_a, connect by name, order-independent.
```verilog
module top_module ( input a, input b, output out );
    mod_a instance1 (.in1(a), .in2(b), .out(out));
endmodule
```

### module_pos
Connect by position, left-to-right per the module's declaration order.
This is Fragile as if the port list changes, every instantiation breaks.
```verilog
module top_module (
    input a, input b, input c, input d,
    output out1, output out2
);
    mod_a instance1 (out1, out2, a, b, c, d);
endmodule
```

### module_name
Connect by name, robust to port-list reordering. Preferred style.
```verilog
module top_module (
    input a, input b, input c, input d,
    output out1, output out2
);
    mod_a instance1 (.out1(out1), .out2(out2),
                 .in1(a), .in2(b), .in3(c), .in4(d));
endmodule
```

### module_shift
Chain 3 D flip-flops into a shift register. Declare internal wires between stages. Clock feeds all instances.
```verilog
module top_module ( input clk, input d, output q );
    wire d1, d2;
    my_dff instance1 (.clk(clk), .d(d),  .q(d1));
    my_dff instance2 (.clk(clk), .d(d1), .q(d2));
    my_dff instance3 (.clk(clk), .d(d2), .q(q));
endmodule
```

### module_shift8
8-bit-wide shift register + 4:1 mux to select delay (0-3 cycles).
Solved the mux with a ternary chain; the intended form is always/case
(see below) — first brush with Procedures.
```verilog
module top_module (
    input clk, input [7:0] d, input [1:0] sel, output [7:0] q
);
    wire [7:0] d1, d2, d3;
    my_dff8 instance1 (.clk(clk), .d(d),  .q(d1));
    my_dff8 instance2 (.clk(clk), .d(d1), .q(d2));
    my_dff8 instance3 (.clk(clk), .d(d2), .q(d3));

    assign q = (sel == 2'b00) ? d  :
               (sel == 2'b01) ? d1 :
               (sel == 2'b10) ? d2 : d3;
endmodule
```
Cleaner mux form (case inside always) — the tool this problem was steering toward:
```verilog
    reg [7:0] q_reg;
    always @(*) begin
        case (sel)
            2'b00: q_reg = d;
            2'b01: q_reg = d1;
            2'b10: q_reg = d2;
            2'b11: q_reg = d3;
        endcase
    end
    assign q = q_reg;
```

### module_add
32-bit adder from two 16-bit add16 blocks. Ripple carry: cout of the
lower block feeds cin of the upper. Same carry-chain pattern used in
the FIR accumulator and CPU ALU.
```verilog
module top_module(
    input [31:0] a, input [31:0] b, output [31:0] sum
);
    wire c1, c2;
    add16 lower(.a(a[15:0]),  .b(b[15:0]),  .cin(1'b0), .sum(sum[15:0]),  .cout(c1));
    add16 upper(.a(a[31:16]), .b(b[31:16]), .cin(c1),   .sum(sum[31:16]), .cout(c2));
endmodule
```

---

# Session 5 — 2026/08/05

## HDLBits — More hierarchy, first Procedures

### module_fadd
Full adder built from scratch, instantiated 3 levels deep (top -> add16 -> add1).
This carry logic is the core of the CPU ALU.
```verilog
module top_module (
    input [31:0] a, input [31:0] b, output [31:0] sum
);
    wire c1, c2;
    add16 lower(.a(a[15:0]),  .b(b[15:0]),  .cin(1'b0), .sum(sum[15:0]),  .cout(c1));
    add16 upper(.a(a[31:16]), .b(b[31:16]), .cin(c1),   .sum(sum[31:16]), .cout(c2));
endmodule

module add1 ( input a, input b, input cin, output sum, output cout );
    assign sum  = a ^ b ^ cin;
    assign cout = a&b | a&cin | b&cin;
endmodule
```

### module_cseladd
Carry-select adder. KEY IDEA: ripple-carry is slow (each stage waits on the
previous carry). Duplicate the upper adder for cin=0 and cin=1, compute both
in parallel, mux the correct one when the real carry arrives.
Trades AREA (2 adders) for SPEED (shorter critical path).
```verilog
module top_module(
    input [31:0] a, input [31:0] b, output [31:0] sum
);
    wire c1, c2, c3;
    wire [15:0] s1, s2;
    add16 lower  (.a(a[15:0]),  .b(b[15:0]),  .cin(1'b0), .sum(sum[15:0]), .cout(c1));
    add16 upper1 (.a(a[31:16]), .b(b[31:16]), .cin(1'b0), .sum(s1),        .cout(c2));
    add16 upper2 (.a(a[31:16]), .b(b[31:16]), .cin(1'b1), .sum(s2),        .cout(c3));
    assign sum[31:16] = c1 ? s2 : s1;
endmodule
```

### module_addsub
Adder-subtractor. XOR as a programmable inverter: b ^ {32{sub}} inverts b when
sub=1. Feed sub into cin too which is the "+1" for two's-complement subtract.
```verilog
module top_module(
    input [31:0] a, input [31:0] b, input sub, output [31:0] sum
);
    wire c1, c2;
    wire [31:0] s1;
    assign s1 = b ^ {32{sub}};
    add16 lower(.a(a[15:0]),  .b(s1[15:0]),  .cin(sub), .sum(sum[15:0]),  .cout(c1));
    add16 upper(.a(a[31:16]), .b(s1[31:16]), .cin(c1),  .sum(sum[31:16]), .cout(c2));
endmodule
```

## Procedures — always blocks

### alwaysblock1
Combinational always block == assign statement. Same hardware, different syntax.
always @(*) for combinational. LHS of assign = wire; LHS in always = reg.
```verilog
module top_module(
    input a, input b,
    output wire out_assign,
    output reg out_alwaysblock
);
    assign out_assign = a & b;
    always @(*) out_alwaysblock = a & b;
endmodule
```

### alwaysblock2
THE big rule: blocking (=) in combinational always, non-blocking (<=) in clocked.
always @(posedge clk) creates a flip-flop and output delayed by one clock.
First flip-flop I've written.
```verilog
module top_module(
    input clk, input a, input b,
    output wire out_assign,
    output reg out_always_comb,
    output reg out_always_ff
);
    assign out_assign = a ^ b;
    always @(*) out_always_comb = a ^ b;
    always @(posedge clk) out_always_ff <= a ^ b;
endmodule
```

---

# Session 6 — 2026/08/06

## HDLBits — Procedures (if/case), More Features (reduction, generate)

### always_if
if statement = 2:1 mux. Combinational only if `out` is ALWAYS assigned.
```verilog
    assign out_assign = (sel_b1 & sel_b2) ? b : a;
    always @(*) begin
        if (sel_b1 & sel_b2) out_always = b;
        else                 out_always = a;
    end
```

### always_if2
LATCH AVOIDANCE (key concept). Missing else -> "keep output unchanged" ->
inferred latch = bug. Fix: assign every output in every path (add else).
```verilog
    always @(*) begin
        if (cpu_overheated) shut_off_computer = 1;
        else                shut_off_computer = 0;
    end
    always @(*) begin
        if (~arrived) keep_driving = ~gas_tank_empty;
        else          keep_driving = 0;
    end
```

### always_case
6:1 mux via case. Needs default to avoid a latch.
```verilog
    always @(*) begin
        case (sel)
            3'b000: out = data0;
            3'b001: out = data1;
            3'b010: out = data2;
            3'b011: out = data3;
            3'b100: out = data4;
            3'b101: out = data5;
            default: out = 4'b0000;
        endcase
    end
```

### always_case2
4-bit priority encoder — position of first high bit. Full 16-case version.
(casez does this far more compactly — see below.)

### always_casez
8-bit priority encoder with casez. z bits = don't-care -> 256 cases collapse
to 9. First match wins = priority is encoded by ordering.
```verilog
    always @(*) begin
        casez (in)
            8'bzzzzzzz1: pos = 3'd0;
            8'bzzzzzz10: pos = 3'd1;
            8'bzzzzz100: pos = 3'd2;
            8'bzzzz1000: pos = 3'd3;
            8'bzzz10000: pos = 3'd4;
            8'bzz100000: pos = 3'd5;
            8'bz1000000: pos = 3'd6;
            8'b10000000: pos = 3'd7;
            default:     pos = 3'd0;
        endcase
    end
```

### always_nolatches
BEST latch-avoidance pattern: assign all outputs a default (0) BEFORE the case,
then override on match. Makes a default: item unnecessary and latches impossible.
```verilog
    always @(*) begin
        up=0; down=0; left=0; right=0;
        case (scancode)
            16'he06b: left  = 1;
            16'he072: down  = 1;
            16'he074: right = 1;
            16'he075: up    = 1;
        endcase
    end
```

### conditional
4-way min from composed 2-way min muxes (ternary). Intermediate wires.
```verilog
    wire [7:0] min1, min2;
    assign min1 = (a < b) ? a : b;
    assign min2 = (c < d) ? c : d;
    assign min  = (min1 < min2) ? min1 : min2;
```

### reduction
Parity = XOR of all bits via reduction operator.
```verilog
    assign parity = ^in;
```

### gates100
100-input gates — reduction operators (no way I'm typing 100 &'s).
```verilog
    assign out_and = &in;
    assign out_or  = |in;
    assign out_xor = ^in;
```

### vector100r
Reverse 100 bits with a for loop in a combinational always block.
```verilog
    integer i;
    always @(*)
        for (i=0; i<100; i=i+1)
            out[i] = in[99-i];
```

### popcount255
Count 1s by summing bits in a loop. (Note: `int` and `$bits` are SystemVerilog.)
```verilog
    integer i;
    always @(*) begin
        out = 0;
        for (i=0; i<255; i=i+1)
            out = out + in[i];
    end
```

### adder100i
100-bit ripple-carry adder. KEY: genvar/generate to instantiate 100 full adders
programmatically instead of by hand. This is how wide datapaths (FIR MAC chain)
get built.
```verilog
    genvar i;
    generate
        for (i=0; i<100; i=i+1) begin : fa_chain
            if (i==0)
                fadd fa (.a(a[i]), .b(b[i]), .cin(cin),       .sum(sum[i]), .cout(cout[i]));
            else
                fadd fa (.a(a[i]), .b(b[i]), .cin(cout[i-1]), .sum(sum[i]), .cout(cout[i]));
        end
    endgenerate

    module fadd(input a, input b, input cin, output sum, output cout);
        assign sum  = a ^ b ^ cin;
        assign cout = (a & b) | (cin & (a ^ b));
    endmodule
```

### bcdadd100
100-digit BCD ripple-carry adder. generate + indexed part-select a[4*i+3 -: 4]
to slice the i-th 4-bit nibble out of the packed 400-bit vector.
```verilog
    wire [99:0] carry;
    genvar i;
    generate
        for (i=0; i<100; i=i+1) begin : bcd_chain
            if (i==0)
                bcd_fadd fa (.a(a[3:0]), .b(b[3:0]), .cin(cin),
                             .cout(carry[0]), .sum(sum[3:0]));
            else
                bcd_fadd fa (.a(a[4*i+3 -: 4]), .b(b[4*i+3 -: 4]), .cin(carry[i-1]),
                             .cout(carry[i]), .sum(sum[4*i+3 -: 4]));
        end
    endgenerate
    assign cout = carry[99];
```