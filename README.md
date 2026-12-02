# RISC-V Custom Bit-Manipulation Extension (`PCNT`, `CLZ`, `CTZ`)

Design, RTL implementation, cycle-accurate verification, and gate-level PPA analysis of a custom bit-manipulation instruction extension integrated into a 32-bit single-cycle **RV32I** RISC-V processor using open-source EDA tools (**Icarus Verilog**, **GTKWave**, and **Yosys**).

---

## Overview

Base RV32I lacks dedicated bit-inspection instructions, forcing software to execute multi-cycle shift-and-mask loops for common bit-level operations. This project extends RV32I with three single-cycle instructions encoded under the reserved **`CUSTOM-0`** opcode (`7'b0001011`):

- **`PCNT rd, rs1`** — Population Count (counts total `1` bits in `rs1`, returning `0–32`).
- **`CLZ rd, rs1`** — Count Leading Zeros (counts consecutive `0` bits from MSB bit 31, returning `0–32`).
- **`CTZ rd, rs1`** — Count Trailing Zeros (counts consecutive `0` bits from LSB bit 0, returning `0–32`).

---

## Custom ISA Specification (`CUSTOM-0`)

All three instructions use the standard 32-bit R-type format with `rs2 = 5'b00000` and `funct7 = 7'b0000000` locked to prevent opcode aliasing:

| Instruction | Assembly Syntax | `funct7` (`[31:25]`) | `rs2` (`[24:20]`) | `funct3` (`[14:12]`) | `opcode` (`[6:0]`) | Example Encoding (`rs1=x1`) |
| :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| **PCNT** | `pcnt rd, rs1` | `0000000` | `00000` | `000` | `0001011` (`0x0B`) | `pcnt x3, x1` → `0x0000818B` |
| **CLZ** | `clz rd, rs1` | `0000000` | `00000` | `001` | `0001011` (`0x0B`) | `clz x4, x1` → `0x0000920B` |
| **CTZ** | `ctz rd, rs1` | `0000000` | `00000` | `010` | `0001011` (`0x0B`) | `ctz x5, x1` → `0x0000A28B` |

---

## Hardware Architecture

- **Logarithmic `PCNT` Adder Tree:** A 5-level balanced parallel reduction tree (`16 -> 8 -> 4 -> 2 -> 1`) achieving $O(\log_2 N)$ combinational depth instead of a 32-stage ripple adder chain.
- **Shared Binary-Search Leading-Zero Counter (`CLZ` & `CTZ`):** Exploits the identity $\text{CTZ}(x) = \text{CLZ}(\text{bit\\_reverse}(x))$. Zero-gate wire reversal feeds a single shared 5-stage binary-search LZC (`16 -> 8 -> 4 -> 2 -> 1`), cutting zero-counting area roughly in half.
- **Single-Cycle RV32I Integration:** Parameterized via `ENABLE_BITMANIP` (`0` = Baseline RV32I, `1` = Extended RV32I). `custom_bitmanip` executes in parallel with the main ALU on `rd1` and writes back through a 4:1 multiplexer (`wb_sel = 2'b11`) in a single clock cycle.

---

## Repository Structure

```text
RISC-V-Custom-Extension/
├── rtl/
│   └── custom_bitmanip.v          # Standalone combinational PCNT/CLZ/CTZ unit
├── processor/
│   ├── pc.v                       # 32-bit Program Counter with halt support
│   ├── reg_file.v                 # 32x32-bit Register File (x0 hardwired to 0)
│   ├── imm_gen.v                  # Immediate generator (I, S, B, U, J formats)
│   ├── alu.v                      # Base RV32I Arithmetic Logic Unit
│   ├── control_unit.v             # RV32I + CUSTOM-0 instruction decoder
│   ├── rv32i_core.v               # Synthesizable single-cycle RV32I top core
│   └── rv32i_soc.v                # Simulation SoC wrapper (IMEM + DMEM)
├── scripts/
│   └── gen_benchmarks.py          # Two-pass RV32I + CUSTOM-0 mini-assembler
├── tb/
│   ├── tb_custom_bitmanip.v       # 425-vector self-checking unit testbench
│   └── tb_rv32i_benchmark.v       # Side-by-side SW vs. Custom RV32I cycle bench
├── results/                       # Simulation logs, hex/asm files, Yosys reports
├── docs/                          # Waveforms, technical report PDF, slides
├── Makefile                       # Automated build, simulation, and synthesis flow
└── README.md
```