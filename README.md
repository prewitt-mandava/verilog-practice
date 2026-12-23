# verilog-practice

Self-directed Verilog work, building toward digital design and physical
design internships. Started August 2026.

## Designs

Each folder holds a module, its testbench, and a short README.

| Folder | What it is |
|---|---|
| `mux2/` | 2:1 mux — first working sim loop |
| `reg8/` | 8-bit register, synchronous reset with enable, reset priority |
| `shift_buffer/` | Parameterized sample buffer for a FIR filter, all taps exposed in parallel |

## HDLBits

`notes.md` — dated session log with solutions and a short note on
what each one taught me.

Verilog Language section complete. Working through Circuits.

## In progress

8-tap FIR filter (`fir8/`): the pipelined version meets 100 MHz post-route
on the Artix-7 XC7A35T (out-of-context). Next: run it on the Basys 3.

## Tools

Icarus Verilog and GTKWave for local simulation, Windows.