# Synchronous 16×8 Dual-Port RAM & Circular Buffer

A synthesizable Verilog implementation of a **16-word × 8-bit Synchronous Dual-Port RAM** with write-enable protection and circular buffer pointer logic, simulated and verified in **Xilinx Vivado 2024.1** (with additional support for Icarus Verilog & GTKWave).

---

## Project Overview

This repository demonstrates how synchronous dual-port memory arrays operate in digital hardware and how independent read/write paths enable high-throughput FIFO/circular buffering without structural access conflicts.

### Key Features
* **16×8 Dual-Port Memory Array:** Declares `reg [7:0] mem [0:15];` with decoupled 4-bit read (`rd_addr [3:0]`) and write (`wr_addr [3:0]`) address buses synchronized to `posedge clk`.
* **Write-Enable Protection (`we`):** Guards memory writes so stored bytes update strictly on active rising clock edges when `we` is asserted, preventing accidental overwrites during idle cycles or address transitions.
* **Circular Buffer Addressing:** Supports continuous modulo-16 pointer wrap-around (`0` to `15`) for streaming read/write operations.
* **Self-Checking Verification (`ram_tb.v`):** Exercises sequential writes, write-enable gating, sequential reads, and simultaneous dual-port read/write cycles for waveform analysis in the Vivado Simulator.

---

## Port Interface

| Signal | Direction | Width | Description |
| :--- | :---: | :---: | :--- |
| `clk` | Input | 1-bit | System clock (active on rising edge) |
| `rst_n` | Input | 1-bit | Active-low synchronous reset |
| `we` | Input | 1-bit | Synchronous write enable (`1` = write allowed) |
| `wr_addr` | Input | 4-bit | Write address pointer (`0x0`–`0xF`) |
| `din` | Input | 8-bit | 8-bit input data byte to be written |
| `rd_addr` | Input | 4-bit | Read address pointer (`0x0`–`0xF`) |
| `dout` | Output | 8-bit | 8-bit registered output data byte |

---

## What I Learned

Through building and verifying this project in **Vivado 2024**, I gained practical experience in RTL memory design and cycle-accurate hardware verification:

* **Synchronous Dual-Port Memory Modeling & BRAM Inference:** Learned how to structure a 2D register array (`reg [7:0] mem [0:15]`) with separate clocked read and write ports so that concurrent reads and writes can occur on the same clock edge—following Vivado synthesis guidelines for clean Block RAM (BRAM) / Distributed RAM inference.
* **Write-Enable Control & Data Integrity:** Understood how gating memory assignments behind a synchronous `we` condition prevents unintended data corruption when address or data lines change between valid transactions.
* **Circular Buffer & Pointer Wrap-Around Logic:** Learned how 4-bit read and write pointers naturally wrap around modulo-16 (`15 → 0`) to implement circular FIFO storage without complex boundary comparators.
* **Behavioral Simulation & Waveform Analysis in Vivado 2024:** Strengthened my verification workflow using the Vivado Behavioral Simulator by driving test stimulus on `negedge clk` to avoid setup/hold race conditions, accounting for 1-cycle registered read latency, and inspecting internal `mem` array contents and bus transitions in the Vivado Waveform Viewer.

---

## Simulation & Waveform Viewing

### 1. Xilinx Vivado 2024.x (Primary Flow)
1. Open **Vivado 2024.1** (or 2024.2) and create a new **RTL Project**.
2. Add `sync_dp_ram.v` (and `circular_buffer.v`, if used) under **Design Sources**.
3. Add `ram_tb.v` under **Simulation Sources** and set it as the top module for simulation.
4. In the **Flow Navigator**, click **Run Simulation → Run Behavioral Simulation**.
5. In the **Waveform Viewer**, add internal memory signals (`mem[0:15]`) alongside `clk`, `we`, `wr_addr`, `din`, `rd_addr`, and `dout`, then click **Zoom Fit** to verify sequential writes, write-enable protection, and simultaneous read/write cycles.

### 2. Alternative CLI Flow (`iverilog` + `gtkwave`)
```bash
# Compile design and testbench
iverilog -o sim.vvp sync_dp_ram.v ram_tb.v

# Run simulation and generate waveform file
vvp sim.vvp

# View signals in GTKWave
gtkwave dump.vcd
