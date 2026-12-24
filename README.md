# RISC-V RV32I Processor with Matrix Multiplication Accelerator

A RISC-V RV32I core written from scratch in SystemVerilog. It will be connected to my [systolic-array matrix multiplication accelerator](https://github.com/SpencerLein/Parameterized-N-x-N-RTL-Matrix-Multiplication-Accelerator) to measure hardware speedup during matrix multiplication operations.

## Status

| Milestone | Status |
| --- | --- |
| Single-cycle RV32I core | 37 of 40 instructions |
| `fence`, `ecall`, `ebreak` | Next |
| Official `riscv-tests` | Planned |
| Memory-mapped accelerator integration | Planned |
| Software vs. hardware matmul benchmark | Planned |
| 5-stage pipeline with forwarding and hazard detection | Planned |

## Architecture

Single-cycle datapath: every instruction completes in one clock.

```text
PC -> Instruction Memory -> Decoder / Register File -> ALU -> Data Memory -> Write Back
```

| Module | Purpose |
| --- | --- |
| `pc.sv` | Program counter with synchronous reset |
| `imem.sv` | 64-word instruction memory, loaded from `sw/program.hex` |
| `decoder.sv` | Generates control signals from the opcode, `funct3` and `inst[30]` |
| `immgen.sv` | Builds I, S, B, U and J immediates |
| `regfile.sv` | 32 x 32-bit registers, two read ports, `x0` is fixed at zero |
| `alu.sv` | Add, subtract, logic, shifts, signed and unsigned conditions |
| `branch_u.sv` | Evaluates all six branch conditions |
| `dmem.sv` | 64-word data memory with byte enables and load extension |
| `rv32i_top.sv` | Connects the datapath, next-PC logic and write-back mux |

## Supported instructions

| Type | Instructions |
| --- | --- |
| Register ALU | `add sub and or xor sll srl sra slt sltu` |
| Immediate ALU | `addi andi ori xori slli srli srai slti sltiu` |
| Upper immediate | `lui auipc` |
| Loads | `lb lh lw lbu lhu` |
| Stores | `sb sh sw` |
| Branches | `beq bne blt bge bltu bgeu` |
| Jumps | `jal jalr` |

## Running the tests

Requires [Icarus Verilog](https://steveicarus.github.io/iverilog/). GTKWave is optional if you want to use waveforms.

Full core (Windows):

```bat
cd riscv-core
if not exist build mkdir build
iverilog -g2012 -Wall -o build\rv32i_top.out rtl\alu.sv rtl\branch_u.sv rtl\decoder.sv rtl\dmem.sv rtl\imem.sv rtl\immgen.sv rtl\pc.sv rtl\regfile.sv rtl\rv32i_top.sv tb\rv32i_top_tb.sv
vvp build\rv32i_top.out
```

Expected result: `PASS`

Single module, for example the data memory:

```bat
iverilog -g2012 -Wall -o build\dmem.out rtl\dmem.sv tb\dmem_tb.sv
vvp build\dmem.out
```

Expected result: `done, 0 errors`

## Verification

Testbenches are self-checking and print any mismatch.

| Testbench | Covers |
| --- | --- |
| `alu_tb` | All 10 operations, including signed vs. unsigned compares and shift edge cases |
| `decoder_tb` | Control signals for ALU, load, store, branch and jump instructions |
| `immgen_tb` | All five immediate formats, positive and negative |
| `regfile_tb` | Writes, reads and write enable |
| `dmem_tb` | Byte, halfword and word access, sign extension, neighboring bytes preserved |
| `fetch_tb` | PC sequencing and instruction fetch |
| `rv32i_top_tb` | Short program using ALU, load and store instructions |
| `lui_tb` | `lui` and `auipc` program (copy `sw/lui.hex` over `sw/program.hex` first) |

Bugs found during processs are found here: [bug_report.md](riscv-core/docs/bug_report.md).

## Limitations

- No `fence`, `ecall` or `ebreak` yet
- Misaligned loads and stores are not supported
- Instruction and data memories are 64 words each
- Not yet run against the official RISC-V tests
- Branches and jumps do not have a full-core regression test yet
