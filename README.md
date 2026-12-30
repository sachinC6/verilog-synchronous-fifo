# Synchronous FIFO in Verilog

Parameterised single-clock FIFO (default 8 bits x 16 words).

## Design
- Synchronous, active-low reset (rst_n)
- Read data is valid the cycle after an accepted read
- Pointers have one extra bit to tell full from empty
- Writes when full and reads when empty are ignored
- Depth is 2**ADDR_W

## Files
- rtl/sync_fifo.v: design
- testbench/tb_sync_fifo.v: self-checking testbench

## Quick start
```bash
git clone https://github.com/sachinC6/verilog-synchronous-fifo.git
cd verilog-synchronous-fifo
iverilog -g2012 -o sim.out rtl/sync_fifo.v testbench/tb_sync_fifo.v
vvp sim.out
```

## Verification
A reference model checks rd_data, full and empty on every test cycle,
with overflow, underflow, simultaneous read/write and random traffic.
Simulator: Icarus Verilog on EDA Playground.

## Waveform
![FIFO waveform](docs/waveform.png)

## Next steps
Assertions, functional coverage and synthesis.
