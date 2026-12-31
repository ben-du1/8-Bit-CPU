# 8-Bit CPU
### UCLA Digital Tapeout F26 Capstone
<img width="1610" height="1116" alt="8bitcpugdsrender" src="https://github.com/user-attachments/assets/415a6950-6230-4957-9c41-5496a460e74b" />

This is a single-cycle, Harvard-architecture 8-bit CPU with a custom ISA designed for UCLA Digital Tapeout F26 Capstone. It has four 8-bit registers with an accumulator (A), an 8-byte instruction memory loaded over SPI, a 4-byte data memory, and 15 instructions across 5 classes: ALU, memory, set-immediate, move and branch. It fits in one Tiny Tapeout tile and meets timing at 50 MHz.

### Credits
- Ben Du (ISA & Architecture Design, CPU & SPI Slave Code, Physical Design)
- Fahad Raihan (Datapath TB)
- Nathan Wang
- Paul Beckett (ALU, Control, CPU, dmem, imem, pc, and registers Test Benches)

### Helpful Commands
To run CPU testbench:
`iverilog -g2012 -Wall -o build/cpu_tb -s cpu_tb   src/pkg/cpu_pkg.sv src/*.sv src/custom_spi_slave/*.sv tb/cpu_tb.sv && vvp build/cpu_tb`

To run SV linter:
`verilator --lint-only -Wall src/pkg/cpu_pkg.sv src/*.sv src/custom_spi_slave/*.sv --top-module cpu`

### TinyTapeout Fork Repository
- Full TinyTapeout project setup can be found at https://github.com/ben-du1/TinyTapeout-8-Bit-CPU
- See `GDS_logs.zip` in the linked repository for full PnR logs

### GDS Viewer
- http://projects.benjamindu.com/TinyTapeout-8-Bit-CPU/

### Table of Contents

- [Architecture Diagram](#architecture-diagram)
- [Place and Route Statistics](#place-and-route-statistics)
- [Register and Memory Information](#register-and-memory-information)
- [Instruction Set Architecture](#instruction-set-architecture)
- [SPI Capability](#spi-capability)

# Architecture Diagram
<img width="591" height="799" alt="DT_8_BIT drawio" src="https://github.com/user-attachments/assets/68a3ab4c-2d07-402e-bed5-dbc10aa23428" />

# Place and Route Statistics

Flow: LibreLane 3.0.17 · PDK: sky130A (sky130_fd_sc_hd) · Target clock: 50 MHz (20 ns)

### Timing Summary (worst across all 9 corners)

| Metric | Setup | Hold |
|---|---|---|
| WNS | 0 ns | 0 ns |
| TNS | 0 ns | 0 ns |
| Failing endpoints (FEPs) | 0 | 0 |
| Worst slack (WS) | **+1.793 ns** (max_ss_100C_1v60) | **+0.128 ns** (min_ff_n40C_1v95) |
| Estimated fmax | **≈ 54.9 MHz** (critical path 18.21 ns) | — |

### Per-Corner Timing

| Corner | Setup WS (ns) | Hold WS (ns) | Max slew violations |
|---|---|---|---|
| nom_tt_025C_1v80 | 10.560 | 0.370 | 11 |
| nom_ss_100C_1v60 | 2.286 | 0.997 | 236 |
| nom_ff_n40C_1v95 | 12.484 | 0.134 | 0 |
| min_tt_025C_1v80 | 10.754 | 0.362 | 0 |
| min_ss_100C_1v60 | 2.824 | 0.980 | 171 |
| min_ff_n40C_1v95 | 12.610 | 0.128 | 0 |
| max_tt_025C_1v80 | 10.391 | 0.380 | 22 |
| max_ss_100C_1v60 | 1.793 | 1.016 | 317 |
| max_ff_n40C_1v95 | 12.375 | 0.140 | 0 |

### Electrical & Power

| Metric | Value |
|---|---|
| Max cap violations | 0 |
| Max fanout violations | 1 (all corners) |
| Max slew violations (worst corner) | 317 (max_ss) |
| Worst clock skew (setup / hold) | 0.284 ns / −0.337 ns |
| Total power (nom_tt) | 1.22 mW (internal 0.898 mW, switching 0.321 mW, leakage 19 nW) |
| Worst IR drop (VPWR) | 0.096 mV |
| Power-grid violations | 0 |

### Area & Utilization

| Metric | Value |
|---|---|
| Die area | 161.0 × 111.52 µm = 17,955 µm² (1 TT tile) |
| Core area | 16,493 µm² |
| Std-cell area | 14,354 µm² |
| Utilization | **87.0%** |
| Std-cell instances | 1,441 (2,171 incl. fill) |
| Sequential cells (flip-flops) | 170 (3,986 µm²) |
| Combinational cells | 711 multi-input + 26 inverters (6,785 µm²) |
| Clock buffers | 64 (1,159 µm²) |
| Timing-repair buffers | 215 (2,064 µm²), incl. 147 hold buffers |
| Antenna diode cells | 29 |
| Tap cells | 225 |
| I/O pins | 45 |

### Routing

| Metric | Value |
|---|---|
| Routed nets | 1,191 |
| Final wirelength | 53,188 µm |
| Longest wire | 310 µm |
| Vias | 11,418 (all single-cut) |
| Detailed-route DRC errors | 0 (converged after 28 iterations) |

# Register and Memory Information

### Registers

| Register | Encoding | Width | Role | Written by | Reset value |
|---|---|---|---|---|---|
| A | `00` | 8 bits | Accumulator: implicit ALU input and destination | ALU, LOAD, COPY/SWAP | `0x00` |
| B | `01` | 8 bits | Immediate target: constants, addresses, branch targets | SET UPPER/LOWER, LOAD, COPY/SWAP | `0x00` |
| C | `10` | 8 bits | General purpose | LOAD, COPY/SWAP | `0x00` |
| D | `11` | 8 bits | General purpose | LOAD, COPY/SWAP | `0x00` |

### Memories

| Memory | Size | Address | Written by | Read by | Reset |
|---|---|---|---|---|---|
| Instruction memory | 8 × 8 bits | PC [2:0] | SPI load | Instruction fetch | Not reset |
| Data memory | 4 × 8 bits | Address register [1:0] | STORE | LOAD, SPI data out | Not reset |

# Instruction Set Architecture

### ALU

| Instruction | Opcode [7:5] | Source [4:3] | Subop [2:0] | Operation |
|---|---|---|---|---|
| ADD | `001` | src | `001` | A ← A + src |
| SUB | `001` | src | `010` | A ← A − src |
| AND | `001` | src | `011` | A ← A & src |
| OR | `001` | src | `100` | A ← A \| src |
| XOR | `001` | src | `101` | A ← A ^ src |
| SR | `001` | src | `110` | Shift right by 1 |
| CMP | `001` | src | `111` | Flags ← A − src (A unchanged) |

### Data Memory

| Instruction | Opcode [7:5] | Address Reg [4:3] | Data Reg [2:1] | Load/Store [0] | Operation |
|---|---|---|---|---|---|
| LOAD | `010` | addr | data | `0` | data ← mem[addr] |
| STORE | `010` | addr | data | `1` | mem[addr] ← data |

### Set Immediate

| Instruction | Opcode [7:5] | Upper/Lower [4] | Immediate [3:0] | Operation |
|---|---|---|---|---|
| SET UPPER | `011` | `0` | imm | B[7:4] ← imm |
| SET LOWER | `011` | `1` | imm | B[3:0] ← imm |

### Move

| Instruction | Opcode [7:5] | Source [4:3] | Destination [2:1] | Copy/Swap [0] | Operation |
|---|---|---|---|---|---|
| COPY | `100` | src | dst | `0` | dst ← src |
| SWAP | `100` | src | dst | `1` | dst ↔ src |

### Branch

Conditions refer to the most recent `CMP X` (or `SUB X`), which compares A with register X.

| Instruction | Opcode [7:5] | Target Reg [4:3] | Condition [2:0] | Taken when | Operation |
|---|---|---|---|---|---|
| BEQ | `101` | target | `000` | A = X | PC ← target |
| BNE | `101` | target | `001` | A ≠ X | PC ← target |
| BGE | `101` | target | `010` | A ≥ X | PC ← target |
| BLT | `101` | target | `011` | A < X | PC ← target |
| BGT | `101` | target | `100` | A > X | PC ← target |
| BLE | `101` | target | `101` | A ≤ X | PC ← target |
| ALWAYS | `101` | target | `110` | always | PC ← target |
| HALT | `101` | `00` | `111` | — | PC holds |

# SPI Capability

### SPI Pins

| Signal | Direction | Pin |
|---|---|---|
| MOSI | Input | `ui_in[0]` |
| CS_n | Input (active low) | `ui_in[1]` |
| SCLK | Input | `ui_in[2]` |
| MISO | Output | `uo_out[7]` |

SPI mode 0 (sample on SCLK rising edge), MSB first.

### Commands

The first byte after CS_n falls is the command. CS_n rising ends the transaction.

| Byte | Command | Accepted in | Following bytes on MOSI | Reply on MISO |
|---|---|---|---|---|
| `0xAA` | Load | IDLE, DONE | Program bytes | — |
| `0xBB` | Run | IDLE | — | — |
| `0xCC` | Data out | Any state | 8 dummy bytes | A, B, C, D, mem[0], mem[1], mem[2], mem[3] |
| Any other byte | Status | Any state | 1 dummy byte | Status byte (see below) |

### Status Byte

| Bits [7:3] | Bits [2:0] |
|---|---|
| `00000` | CPU state |

| State | Encoding | Meaning | Entered from |
|---|---|---|---|
| IDLE | `000` | Waiting; CPU held in reset | Hardware reset; LOAD (when finished) |
| LOAD | `001` | Receiving program bytes | IDLE or DONE (on `0xAA`) |
| RUN | `010` | Executing | IDLE (on `0xBB`) |
| DONE | `011` | Halted; results valid | RUN (when HALT instruction executes) |
