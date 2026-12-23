# 8-Tap FIR Filter

## Overview
An 8-tap finite impulse response (FIR) filter in Verilog, written for the Basys 3 (Artix-7 XC7A35T). Each clock cycle, a new signed sample shifts into a delay line of the last 8 inputs. Each stored sample is multiplied by its coefficient, and the products are summed:

```
out[n] = h[0]·x[n] + h[1]·x[n-1] + ... + h[7]·x[n-7]
```

This folder has two versions:

| File | Version | Description |
|---|---|---|
| `fir8.v` / `fir8_tb.v` | v1 | Combinational multiply-and-add, placeholder coefficients (all 16) |
| `fir8_v2.v` / `fir8_v2_tb.v` | v2 | Pipelined multiply-and-add, symmetric low-pass coefficients |
| `test_fir8_v2.py` / `fir8_v2_file_tb.v` | v2 | Self-checking Python test script and the testbench it runs |
| `results.csv` | v2 | PASS/FAIL results from the last run of the test script |
| `fir8.xdc` | both | Timing constraints: 100 MHz clock, I/O delays |
| `synth.tcl` / `synth_v2.tcl` | v1 / v2 | Vivado synthesis and implementation scripts |

## Interface
Both versions have the same parameters and ports.

### Parameters
| Parameter | Default | Description |
|---|---|---|
| `TAPS` | 8 | Number of filter taps (length of the delay line). |
| `BIT_WIDTH` | 8 | Width of the input samples and coefficients, in bits. |

### Ports
| Port | Dir | Width | Description |
|---|---|---|---|
| `clk` | input | 1 | System clock. All registers update on the rising edge. |
| `rst_n` | input | 1 | Asynchronous, active-low reset. Clears all registers to 0. |
| `en` | input | 1 | Clock enable. When low, all registers hold their values. |
| `x_in` | input | `BIT_WIDTH` | Signed input sample. |
| `out` | output | 19 | Signed filter output. Combinational in v1; driven directly from a register in v2. |

### Coefficients
| Tap | h[0] | h[1] | h[2] | h[3] | h[4] | h[5] | h[6] | h[7] |
|---|---|---|---|---|---|---|---|---|
| v1 | 16 | 16 | 16 | 16 | 16 | 16 | 16 | 16 |
| v2 | -3 | 5 | 29 | 64 | 64 | 29 | 5 | -3 |

## How to Run
Simulation, from this folder:

```
iverilog -o firtest fir8.v fir8_tb.v
vvp firtest

iverilog -o firtest_v2 fir8_v2.v fir8_v2_tb.v
vvp firtest_v2
```

Self-checking test for v2, also from this folder (needs Python 3, no extra packages):

```
python test_fir8_v2.py
```

Open the waveforms with `gtkwave fir8_tb.vcd` or `gtkwave fir8_v2_tb.vcd`.

Synthesis and timing (Vivado, no board needed). In the Vivado Tcl Shell:

```
cd C:/Users/prewi/verilog-practice/fir8
source synth.tcl
source synth_v2.tcl
```

v1 writes `util_impl.rpt` and `timing_impl.rpt`; v2 writes `util_impl_v2.rpt` and `timing_impl_v2.rpt`.

## Verification
### Impulse testbenches
`fir8_tb.v` and `fir8_v2_tb.v` run an impulse-response test: hold reset for 2 cycles, apply a single sample of `1` followed by zeros, and print `out` once per cycle. An impulse should make the filter read out its coefficients in order, then return to 0.

- **v1** (10 cycles): `out` = 16 on cycles 0–7, then 0.
- **v2** (16 cycles): `out` = -3, 5, 29, 64, 64, 29, 5, -3 on cycles 4–11, with 0 before and after.

Both match their coefficients. These two testbenches only print values, so they are checked by eye.

### Python test script (v2 only)
`test_fir8_v2.py` writes the input samples to `samples.txt` and simulates `fir8_v2.v` with `fir8_v2_file_tb.v`, which writes `out` to `output.txt` once per clock. The script calculates the expected output from the 8 coefficients, including the 4-clock latency, and compares every clock.

| Test | Clocks | Input | Result |
|---|---|---|---|
| `impulse` | 13 | A single `1`, then zeros | PASS |
| `random` | 1012 | 1000 random samples from -128 to 127 | PASS |
| `full_scale` | 60 | Runs of 127 and -128, then the patterns that give the largest and smallest possible outputs (25,660 and -25,850) | PASS |
| `en_low` | 1012 | 1000 random samples with `en` randomly going low | PASS |

Every test ends with 12 zeros so the last samples make it all the way through the pipeline. The random tests use a fixed seed, so every run uses the same inputs.

## Design Notes
- **v2 pipeline stages:** shift register → products → first adder level (4 sums) → second adder level (2 sums) → output register.
- **Why pipeline it:** In v1 the whole multiply-and-add is one combinational block, so a sample has to go through a multiplier and the full adder chain before it reaches `out`, all in one clock. In Vivado that path took 11.7 ns through 17 logic levels, and v1 fails timing at 100 MHz (WNS = -4.711 ns). v2 puts a register after every stage, so each path only has to get through one multiply or one add per clock. v2 meets 100 MHz with 4.391 ns of slack.
- **Latency:** A sample's h[0] term shows up at `out` 4 clocks after the sample is captured:
  - Cycle 0: `shift_reg[0]` captures `x_in`
  - Cycle 1: `prod` registers capture the products
  - Cycle 2: `sum_lvl1` captures the pairwise sums
  - Cycle 3: `sum_lvl2` captures the 4-tap sums
  - Cycle 4: `out` gets the full sum
- **Bit widths:** Each stage is sized so it can't overflow. An 8-bit signed sample times an 8-bit signed coefficient needs 16 bits (`prod`). Adding two numbers can need one more bit, so each adder level adds 1: 17 bits (`sum_lvl1`), 18 (`sum_lvl2`), 19 (`out`). That's 3 extra bits for summing 8 products, since 8 = 2^3.
- **Why symmetric coefficients:** When h[k] = h[7-k], the filter has linear phase. Every frequency gets delayed by the same amount (3.5 samples for 8 taps), so the shape of the signal isn't distorted.

## v1 vs. v2
Post-route results from Vivado 2025.2, out-of-context, part `xc7a35tcpg236-1`, 10 ns (100 MHz) clock, same `fir8.xdc` for both.

| | v1 | v2 |
|---|---|---|
| Coefficients | All 16 (placeholder) | Symmetric low-pass |
| Output | Combinational | Registered |
| Adder structure | One combinational block | 3-level pipelined tree |
| Latency (sample captured → h[0] at `out`) | 0 cycles | 4 cycles |
| Slice LUTs | 78 | 111 |
| Flip-flops | 64 | 188 |
| DSP slices | 0 | 6 |
| WNS at 100 MHz | -4.711 ns (fails) | +4.391 ns (met) |

## Known Limitations
- v2's coefficients add up to 190, so the filter has a DC gain of 190 instead of 1. A full-scale input of 127 gives 127 × 190 = 24,130, which still fits in 19 bits, but the output isn't scaled back to the input range. Since 190 isn't a power of 2, a bit shift can't bring it back to exactly 1.
- v2 doesn't use the coefficient symmetry. Since h[0] = h[7], h[1] = h[6], and so on, the matching samples could be added together first and then multiplied, which would need 4 multipliers instead of 8. The DSP48E1 slices on the Artix-7 have a built-in pre-adder for this.
- v1's coefficients are all identical, so its impulse test cannot detect taps wired in the wrong order.
- The output width is hardcoded at 19 bits, and v2's adder tree is written out for exactly 8 taps. Changing `TAPS` or `BIT_WIDTH` will not work without rewriting the datapath.
- Only v2 has a self-checking test. v1 is only tested with an impulse, checked by eye.
- Reset is only tested at the start of a simulation, not mid-stream.
- Max clock frequency hasn't been measured. v2 has only been checked at 100 MHz.
- Synthesized out-of-context only; not yet run on the Basys 3.