# RISC-V RV32I Processor with Custom Matrix Multiplication Coprocessor

A custom implementation of a RISC-V RV32I core integrated with a hardare matrix multiplication accelerator, eventually designed and verified using open-source EDA tools. See [Limitations](#limitations) for project progress.

## Features

* **RV32I Core(ONGOING):** Implements base integer instructions with support for instruction and data memory interfaces.
* **Matrix Multiplication Coprocessor(ONGOING):** Custom hardware accelerator designed to speed up matrix operations coupled with the RV32I core.
* **Simulation Flow(ONGOING):** Verified using Icarus Verilog(`iverilog`) and `vvp`, with waveform inspection using GTKWave.
* **Synthesis Ready(ONGOING):** Configured for logic synthesis and netlist generation using Yosys.

## Project structure

```text
rtl/
    alu.sv
    regfile.sv
tb/
    alu_tb.sv
    regfile_tb.sv
scripts/

sw/

docs/
    How it works
    testbench.md
synth/
    constraints.sdc
    synth.ys
.gitignore
alu.out
alu.vcd
README.md
LICENSE
```

---

### Prerequisites

Ensure that you have **Icarus Verilog** and **GTKWave** installed and added to your system PATH.

### Running (Windows / Icarus Verilog)

1. Compile the RTL and testbench using `iverilog`:

   ```bash
    iverilog -g2012 -o alu.out rtl\alu.sv tb\alu_tb.sv
    vvp alu.out

2. Execute compiled simulation via `vvp` to generate VCD waveform:

   ```bash
    gtkwave alu.vcd


### ONGOING CHANGES AND IMPLEMENTATION NOT READY FOR USER

<!-- 3. Open waveform in GTKWave to inspect signals:

   ```bash
    gtkwave sim\tb_rv32i_top.vcd

4. To run logic synthesis and export a structural netlist using YoWASP yosys via `python`:

    ```bash
    yowasp yosys -s synth.ys

    ```

   To run via `yosys`:

    ```bash
    yosys -s synth.ys -->

## Limitations

* Completed: ALU design and testbench have been verified through simulation.
* Current Progress: Currently working on the register file `riscv-core/rtl/regfile.sv` along with its testbench.
