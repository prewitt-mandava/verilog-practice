# Session 1 — HDLBits Notes

## step_one
Output a constant 1.
```verilog
module top_module( output one );
    assign one = 1;
endmodule
```

## zero
Output a constant 0.
```verilog
module top_module(
    output zero
);
    assign zero = 0;
endmodule
```

## wire
One input, one output — behaves like a wire.
```verilog
module top_module( input in, output out );
    assign out = in;
endmodule
```

## wire4
3 inputs, 4 outputs with specific connections (a->w, b->x, b->y, c->z).
Used concatenation operator to do it in one line.
```verilog
module top_module(
    input a,b,c,
    output w,x,y,z );
    assign {w,x,y,z} = {a,b,b,c};
endmodule
```