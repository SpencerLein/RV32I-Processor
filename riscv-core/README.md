# RISC-V RV32I Processor with Custom Matrix Multiplication Coprocessor

A custom implementation of a RISC-V RV32I core integrated with a hardare matrix multiplication accelerator, eventually designed and verified using open-source EDA tools. See [Limitations](#limitations) for project progress.

## Features

* **RV32I Core(ONGOING):** Implements base integer instructions with support for instruction and data memory interfaces.
* **Matrix Multiplication Coprocessor(ONGOING):** Custom hardware accelerator designed to speed up matrix operations coupled with the RV32I core.
* **Simulation Flow(ONGOING):** Verified using Icarus Verilog(`iverilog`) and `vvp`, with waveform inspection using GTKWave.
* **Synthesis Ready(ONGOING):** Configured for logic synthesis and netlist generation using Yosys.

## Project structure

```text
build/
    alu.out
    alu.vcd
    decoder.out
    decoder.vcd
    dmem.out
    dmem.vcd
    fetch.out
    immem.vcd
    immgen.out
    pc.out
    regfile.out
    regfile.vcd
    rv32i_top.out
    rv32i_top.vcd
docs/
    bug_report.md
    How it works
    testbench.md
MakeFile/

rtl/
    alu.sv
    decoder.sv
    dmem.sv
    imem.sv
    immgen.sv
    pc.sv
    regfile.sv
    rv32i_top.sv
scripts/

sw/
    program.hex
tb/
    alu_tb.sv
    decoder_tb.sv
    dmem_tb.sv
    fetch_tb.sv
    immgen_tb.sv
    regfile_tb.sv
    rv32i_top_tb.sv
.gitignore
README.md
LICENSE
```

---

### Prerequisites

Ensure that you have **Icarus Verilog** and **GTKWave** installed and added to your system PATH.

### Running (Windows / Icarus Verilog)

1. Compile the RTL and testbench using `iverilog`:

   ```bash
    iverilog -g2012 -o rv32i_top.out rtl\alu.sv rtl\regfile.sv rtl\immgen.sv rtl\pc.sv rtl\imem.sv rtl\decoder.sv rtl\dmem.sv rtl\rv32i_top.sv tb\rv32i_top_tb.sv
    vvp rv32i_top.out

2. Execute compiled simulation via `vvp` to generate VCD waveform:

   ```bash
    gtkwave rv32i_top.vcd


### ONGOING CHANGES AND IMPLEMENTATION NOT READY FOR USER

<!--
1. To run logic synthesis and export a structural netlist using YoWASP yosys via `python`:

    ```bash
    yowasp yosys -s synth.ys

    ```

   To run via `yosys`:

    ```bash
    yosys -s synth.ys -->

## Limitations

* Completed: created a single-cycle datapath, not yet 5-staged
* Current Progress: Currently working on pipeling registers, forwarding/hazard units, branch/jump.
