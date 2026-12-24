# verilog-practice

Self-directed Verilog work, building toward digital design and physical
design internships. Started August 2026.

## Designs

Each folder holds a module and its testbench. `fir8/` and
`rising_edge_detector/` also have their own READMEs.

| Folder | What it is |
|---|---|
| `mux2/` | 2:1 mux — first working sim loop |
| `reg8/` | 8-bit register with enable and asynchronous active-low reset, reset priority |
| `shift_buffer/` | 4-tap, 8-bit sample buffer for a FIR filter, all taps exposed in parallel |
| `rising_edge_detector/` | One-clock pulse on each rising edge of a synchronous input |
| `parameterized_counter/` | Up counter with enable, terminal count, and a self-checking testbench |
| `fir8/` | 8-tap FIR filter, combinational (v1) and pipelined (v2), with Vivado timing reports |

## HDLBits

`notes.md` — dated session log with solutions and a short note on
what each one taught me.

Verilog Language section complete. Working through Circuits.

## In progress

8-tap FIR filter (`fir8/`): the pipelined version meets 100 MHz post-route
on the Artix-7 XC7A35T (out-of-context). Next: run it on the Basys 3.

## Tools

Icarus Verilog and GTKWave for local simulation, Windows.