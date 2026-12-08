# Single-Cycle RISC-V Processor in VHDL

<div dir="rtl">

## پردازنده تک‌سیکلی RISC-V با VHDL

پروژه پایانی درس **معماری کامپیوتر**، دانشگاه صنعتی امیرکبیر، نیم‌سال دوم ۱۴۰۳، استاد: دکتر احمد شعبانی
دانشجو: **عبدالمتین احمدی**

در این پروژه یک پردازنده RISC-V به صورت **تک‌سیکلی (Single-Cycle)** با زبان VHDL در Vivado پیاده‌سازی شده است. پردازنده در هر سیکل یک دستور را از حافظه دستورات می‌خواند، دیکود و اجرا می‌کند. اجزای آن عبارت‌اند از: شمارنده برنامه (PC)، حافظه دستورات، مولد immediate، فایل رجیستر، ALU، مالتی‌پلکسر، حافظه داده و واحد کنترل. دستورات `add`، `sub`، `and`، `or`، `addi`، `andi`، `ori` و همچنین `lw` و `sw` (بخش امتیازی) پشتیبانی می‌شوند.

</div>

---

## Overview

Final project for **Computer Architecture** (Amirkabir University of Technology, Spring 2025).
A single-cycle CPU for a subset of RV32I, written in VHDL for Xilinx Vivado. Each clock cycle fetches, decodes and executes one instruction.

![Datapath](images/datapath.png)

## Supported instructions

| Type | Instructions | opcode |
|---|---|---|
| R-type | `add`, `sub`, `and`, `or` | `0110011` |
| I-type | `addi`, `andi`, `ori` | `0010011` |
| Load | `lw` | `0000011` |
| Store | `sw` | `0100011` |

## Components

| File | Description |
|---|---|
| `src/PC.vhd` | 6-bit program counter, `PC ← PC + 4` every cycle |
| `src/InstMem.vhd` | 64-byte instruction memory, byte addressed, little-endian |
| `src/ImmediateGen.vhd` | Builds the I-type or S-type immediate and sign-extends it to 32 bits |
| `src/RegisterFile.vhd` | 32 × 32-bit registers, 2 read ports, 1 write port, `x0 = 0` |
| `src/ALU.vhd` | ADD / SUB / AND / OR |
| `src/ALU_MUX.vhd` | Selects register or immediate for ALU input B |
| `src/DataMem.vhd` | 64-byte data memory, byte addressed, little-endian |
| `src/ControlUnit.vhd` | Decodes the instruction into control signals |
| `src/RISCV.vhd` | Top module that wires the datapath |
| `src/riscv_pkg.vhd` | Test programs (machine code) |
| `sim/RISCV_tb.vhd` | Testbench |

### Control signals

| Signal | Meaning |
|---|---|
| `BSel` | ALU input B: 0 = register, 1 = immediate |
| `ImmSel` | Immediate format: 0 = I-type, 1 = S-type |
| `ALUsel[1:0]` | 00 = ADD, 01 = SUB, 10 = AND, 11 = OR |
| `RegWEn` | Register write enable |
| `MemRW` | 1 = write data memory (`sw`) |
| `WBSel` | Write-back: 0 = ALU result, 1 = data memory |

## Test programs

The four programs from the project handout are stored in `src/riscv_pkg.vhd`. The machine code and expected results come from `tools/riscv_model.py`, a small assembler and reference model.

| Code | Program | Expected result |
|---|---|---|
| 1 | `addi x1,x0,5` · `addi x2,x0,10` · `addi x3,x0,7` · `add x4,x1,x2` · `add x5,x4,x3` | x1=5, x2=10, x3=7, x4=15, x5=22 |
| 2 | `addi x1,x0,12` · `addi x2,x0,10` · `and x3,x1,x2` · `or x4,x1,x2` | x1=12, x2=10, x3=8, x4=14 |
| 3 | `addi x1,x0,20` · `addi x2,x1,-5` · `andi x3,x1,0x0F` · `ori x4,x2,0x01` | x1=20, x2=15, x3=4, x4=15 |
| 4 | `addi x1,x0,8` · `addi x2,x0,42` · `sw x2,0(x1)` · `addi x1,x1,-3` · `lw x3,3(x1)` | x1=5, x2=42, Mem[8]=42, x3=42 |

## How to run (Vivado)

1. Create a new RTL project in Vivado.
2. Add every file in `src/` as a design source.
3. Add `sim/RISCV_tb.vhd` as a simulation source and set it as the top module.
4. In `RISCV_tb.vhd`, set `PROGRAM` to 1, 2, 3 or 4.
5. Run **Behavioral Simulation**. Add `uut/U_RF/registers` (and `uut/U_DMEM/ram` for Code 4) to the waveform and compare with the table above.

To regenerate the machine code or expected values:

```bash
python tools/riscv_model.py
```

## Report

- [`docs/RISCV_SingleCycle_Report.pdf`](docs/RISCV_SingleCycle_Report.pdf): project report
- [`docs/report/`](docs/report/): LaTeX source and figures

The code in this repository is a cleaned-up version of the code in the report. Changes:

- **Little-endian memories:** instruction and data memory now store the least significant byte at the lowest address. This fixes the byte-order problem described in the report.
- **S-type immediate for `sw`:** `ImmediateGen` gets an `ImmSel` input, as the handout suggests. Without it, `sw` takes its offset from the wrong bits.
- **Compile fixes:** `end TopModule;` became `end RISCV;`, and the data-memory read is now a plain process.
- **Testbench:** the program is selected with a generic, and the simulation stops after 16 cycles.

## Author

Abdolmatin Ahmadi

Supervisor: Dr. Ahmad Shabani

## License

[MIT](LICENSE)
