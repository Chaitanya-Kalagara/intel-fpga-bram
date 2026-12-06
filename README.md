# Intel FPGA on-chip RAM (Quartus Prime Lite)

Synthesizable Verilog RAM blocks that Quartus infers into dedicated block RAM
(M9K on Cyclone IV/10 LP, M10K on Cyclone V), not logic cells.

| File | What it is |
|---|---|
| `rtl/ram_sp.v`  | Single-port RAM: `clk, en, we, addr, din, dout` |
| `rtl/ram_sdp.v` | Simple dual-port RAM: write port `we, waddr, din`, read port `re, raddr, dout` |
| `tb/tb_ram.v`   | Self-checking testbench for both modules |
| `sim_log.txt`   | Simulation result (PASS: 2542 checks, 0 errors) |
| `waveform.png`  | Short timing example |
| `run_quartus.tcl` | One-command Quartus compile |

## Parameters
`DATA_WIDTH` (default 8), `ADDR_WIDTH` (default 10, depth = 2^ADDR_WIDTH = 1024), `INIT_FILE` (optional `$readmemh` hex file).

## Timing
* Synchronous write and read on the rising edge of `clk`.
* Read latency: **1 clock**.
* Read-during-write to the same address returns the **old** data (native block-RAM behaviour, no bypass logic).
* `ram_sp`: when `en = 0` the RAM is idle and `dout` holds its last value.

## Instantiate
```verilog
ram_sp #(.DATA_WIDTH(16), .ADDR_WIDTH(12)) u_ram (
    .clk(clk), .en(1'b1), .we(we), .addr(addr), .din(din), .dout(dout));
```

## Tests in tb_ram.v
1. Write all 1024 words, read all back
2. First and last address
3. 1000 random back-to-back reads and writes
4. `en = 0` holds `dout` and blocks writes
5. Read-during-write returns old data
6. Dual-port: write one address and read another in the same cycle

## Run the simulation (Icarus Verilog, free)
```
iverilog -g2005 -o sim.out tb/tb_ram.v rtl/ram_sp.v rtl/ram_sdp.v
vvp sim.out
```
ModelSim/Questa: `vlog rtl/*.v tb/tb_ram.v` then `vsim -c tb_ram -do "run -all"`.

## Compile in Quartus Prime Lite
```
quartus_sh -t run_quartus.tcl
```
Then check `output_files/ram_sp_demo.fit.summary`: *Total block memory bits* should be 8,192 (1024 x 8) with 1 M10K block and no memory in logic registers.
