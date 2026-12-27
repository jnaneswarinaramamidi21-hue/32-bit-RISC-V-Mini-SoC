
# Design and Verification of a 32-bit RISC-V Mini-SoC using SystemVerilog

## Project Overview
This project focuses on the design and verification of an educational 32-bit single-cycle RISC-V processor using Verilog/SystemVerilog. The processor integrates essential CPU components to execute arithmetic, logical, memory access, and conditional branch instructions.

## Architecture and Modules

The processor consists of the following modules:

- **Arithmetic Logic Unit (ALU):** Performs arithmetic and logical operations.
- **Register File:** 32 × 32-bit registers with two read ports and one write port.
- **Control Unit:** Generates control signals based on instruction opcodes.
- **Program Counter (PC):** Maintains the address of the current instruction.
- **Instruction Memory:** Stores the program instructions.
- **Data Memory:** Supports load and store operations.
- **Top-Level CPU:** Integrates all the processor components.

## Instructions Implemented

- **Arithmetic:** ADD, SUB, ADDI
- **Logical:** AND, OR, XOR
- **Memory Access:** LW, SW
- **Branch:** BEQ

Note: This is a partial RV32I-style educational implementation, not a complete RV32I processor.

## Tools and Technologies

- Verilog / SystemVerilog
- Icarus Verilog
- EDA Playground

## Verification and Simulation

The processor was verified using a SystemVerilog testbench.

The integrated testbench checks:

1. ADDI instruction execution
2. Register-to-register ADD operation
3. Store Word (SW)
4. Load Word (LW)
5. Branch operand comparison
6. Conditional branch execution
7. Skipping an instruction after a taken branch
8. Execution of the instruction after branching
9. Protection of the zero register (x0)

**Simulation Result:** All 9 integration test cases passed successfully using Icarus Verilog.

## Project Structure

```text
32-bit-RISC-V-Mini-SoC/
│
├── design.sv
├── testbench.sv
└── README.md
```

## Future Enhancements

- Extend support for additional RV32I instructions.
- Implement a dedicated immediate generator.
- Add more comprehensive verification and assertions.
- Perform RTL synthesis and FPGA implementation.

