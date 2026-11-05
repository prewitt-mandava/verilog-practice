# Rising Edge Detector
## Overview
This code looks for a rising edge on the input in and then generates a pulse on the rising edge of in. 
## Interface
| Port | Dir | Width | Description |
|---|---|---|---|
| `clk` | input | 1 | System clock. All flip-flops update on the rising edge. |
| `rst` | input | 1 | Asynchronous, active-high reset. Clears both internal flip-flops to 0. |
| `in` | input | 1 | Signal being monitored. Assumed synchronous to `clk`; an asynchronous source (e.g. a push button) needs a synchronizer first. |
| `pulse` | output | 1 | Goes high for exactly one clock cycle, starting at the first rising `clk` edge after `in` changes from 0 to 1. |
## Block Diagram
![Block diagram](rising_edge_block_diagram.jpeg)
## How to Run
## Verification
## Design Notes
## Known Limitations
