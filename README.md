# Hawkeye Merl

A single-cycle RISC-V (RV32I subset) processor core implemented in Chisel (Scala).

This project was developed as part of the hands-on, research-driven digital design and computer architecture curriculum offered at the **Micro Electronics Research Lab (MERL) at UIT University (UITU)**, under the instruction and mentorship of **Sir Talha Ahmed**. The course's practical, research-oriented methodology provided essential foundational knowledge for designing, implementing, and verifying this processor core.

The processor executes instructions in a single clock cycle, featuring Harvard-style separated instruction and data memories, immediate generation, a 32-entry register file, branch evaluation, and a 10-operation arithmetic logic unit (ALU).

---

## Architecture Overview

Hawkeye Merl implements a classic single-cycle microarchitecture. Instruction fetch, instruction decode, register fetch, ALU execution, data memory access, and register write-back all execute combinationally within one clock cycle. The program counter is updated on each rising clock edge.

### Datapath Schematic

![Hawkeye Merl RISC-V Datapath Schematic](<RISCV Logisim.png>)

### Block Diagram

```text
                        +--------------------+
                        |   InstructionMem   |
                   +--->| (1024 x 32-bit ROM)|----+
                   |    +--------------------+    | instr[31:0]
                   |                              |
         +---------+--------+                     v
  +----->|  Programcounter  |          +--------------------+
  |      |     (PC Reg)     |          |   Decode & Regs    |
  |      +------------------+          | - TypeDecode       |
  |                                    | - ControlDecode    |
  |   +------------------------+       | - ImmediateGen     |
  |   |      NextPcSelect      |       | - RegisterFile(32) |
  |   | - PC + 4               |       +--------------------+
  +---| - PC + imm (Branch/JAL)|                  |
      | - rs1 + imm (JALR)     |<----+            v
      +------------------------+     |       +----------+
                   ^                 |       | Operand  |
                   |                 |       |  A / B   |
          +-----------------+        |       +----------+
          |  BranchControl  |        |            |
          |  (BEQ, BNE,     |        |            v
          |   BLT, BGE,     |        |      +------------+
          |   BLTU, BGEU)   |        |      | ALU / Ctrl |
          +-----------------+        |      +------------+
                   ^                 |            | alu_out
                   |                 |            v
                   +-----------------+     +--------------+
                                           |  DataMemory  |
                                           | (4096 words) |
                                           +--------------+
                                                  |
                                                  v
                                           +--------------+
                                           |  Write-Back  |
                                           | (to RegFile) |
                                           +--------------+
```

---

## Memory Specifications

The processor implements separated Harvard-architecture instruction and data memories:

* Instruction memory: 1024 × 32-bit words = 4 KiB
  * Addressed on 32-bit word boundaries via `pc >> 2`.
  * Initialized at elaboration or test time from hex text files using `loadMemoryFromFile`.
* Data memory: 4096 × 32-bit words = 16 KiB
  * Synchronous read/write internal RAM embedded directly in `Top.scala`.
  * Addressed on word boundaries using ALU output bits `[11:2]`.

---

## Module Breakdown

The core logic resides in `src/main/scala/Hawkeye`:

| Module | File | Description |
| :--- | :--- | :--- |
| Top | `Top.scala` | Top-level processor module connecting datapath, control units, instruction memory, and data memory. |
| Programcounter | `Programcounter.scala` | 32-bit program counter register. Increments by 4 sequentially or latches target addresses during branches and jumps. |
| InstructionMem | `InstructionMem.scala` | 4 KiB instruction ROM (1024 × 32-bit words) initialized from external hex files. |
| TypeDecode | `TypeDecode.scala` | Slices opcode `instr[6:0]` to identify instruction formats (R, I, Load, Store, Branch, JALR, JAL, LUI, AUIPC). |
| ControlUnit | `ControlUnit.scala` | High-level control entity wrapping `TypeDecode`. |
| ControlDecode | `ControlDecode.scala` | Translates decoded types into datapath control lines (`regW`, `memW`, `memR`, `memToReg`, `branch`, `aSel`, `bSel`, `link`). |
| RegisterFile | `RegisterFile.scala` | 32 general-purpose 32-bit registers with two asynchronous read ports and one synchronous write port. Register `x0` is hardwired to 0. |
| ImmediateGen | `ImmediateGen.scala` | Extracts and sign-extends 32-bit immediate values for I, S, B, U, and J instruction formats. |
| ImmediateSelect | `ImmediateSelect.scala` | Selects immediate format control encoding. |
| OperandA | `OperandA.scala` | Multiplexer selecting ALU Operand A from `rs1`, `PC` (for JAL/AUIPC), or `0` (for LUI). |
| OperandB | `OperandB.scala` | Multiplexer selecting ALU Operand B from register `rs2` or sign-extended immediate. |
| AluControl | `AluControl.scala` | Generates 4-bit ALU operation codes from `aluOp`, `funct3`, and `funct7`. |
| ALU | `ALU.scala` | 32-bit signed arithmetic logic unit implementing 10 distinct operations. |
| AluOp | `AluOp.scala` | Package object defining ALU opcode constants, funct3/funct7 masks, and the `Config` trait. |
| BranchControl | `BranchControl.scala` | Evaluates branch conditions (BEQ, BNE, BLT, BGE, BLTU, BGEU) using signed and unsigned comparisons. |
| NextPcSelect | `NextPcSelect.scala` | Selects next PC source (`PC + 4`, branch/jump target `PC + imm`, or JALR target `(rs1 + imm) & ~1`). |

---

## Instruction Set Support (RV32I Subset)

The core implements the following RV32I base integer instructions:

* R-Type: `ADD`, `SUB`, `SLL`, `SLT`, `SLTU`, `XOR`, `SRL`, `SRA`, `OR`, `AND`
* I-Type Arithmetic & Logic: `ADDI`, `SLTI`, `SLTIU`, `XORI`, `ORI`, `ANDI`, `SLLI`, `SRLI`, `SRAI`
* Memory Access: `LW`, `SW`
* Branch Instructions: `BEQ`, `BNE`, `BLT`, `BGE`, `BLTU`, `BGEU`
* Jump Instructions: `JAL`, `JALR`
* Upper Immediate Instructions: `LUI`, `AUIPC`

---

## Repository Structure

```text
├── build.sbt                  # SBT build configuration (Scala 2.12.13, Chisel 3.4.3)
├── build.sc                   # Mill build configuration
├── project/
│   └── build.properties       # SBT launcher version
├── RISCV Logisim.png          # Datapath circuit schematic diagram
└── src/
    ├── main/
    │   ├── resources/
    │   │   └── Inst.txt       # Sample instruction hex file
    │   └── scala/
    │       └── Hawkeye/       # Processor implementation sources
    │           ├── ALU.scala
    │           ├── AluControl.scala
    │           ├── AluOp.scala
    │           ├── BranchControl.scala
    │           ├── ControlDecode.scala
    │           ├── ControlUnit.scala
    │           ├── ImmediateGen.scala
    │           ├── ImmediateSelect.scala
    │           ├── InstructionMem.scala
    │           ├── NextPcSelect.scala
    │           ├── OperandA.scala
    │           ├── OperandB.scala
    │           ├── Programcounter.scala
    │           ├── RegisterFile.scala
    │           ├── Top.scala
    │           └── TypeDecode.scala
    └── test/
        ├── resources/         # RISC-V assembled hex test programs
        │   ├── alltypes.txt   # Multi-instruction test program
        │   ├── bgeu.txt       # Unsigned branch test program
        │   ├── fibonacci.txt  # Fibonacci sequence test program
        │   ├── jal.txt        # Jump and Link test program
        │   └── program.txt    # Arithmetic instruction suite
        └── scala/
            └── Hawkeye/       # Unit and integration testbenches
                ├── ALUtest.scala
                ├── AluControltest.scala
                ├── BranchControltest.scala
                ├── ControlDecodetest.scala
                ├── ControlUnittest.scala
                ├── ImmediateGen.scala
                ├── InstructionMemtest.scala
                ├── PCtest.scala
                ├── RegisterFiletest.scala
                ├── TopTestAll.scala
                ├── TopTestAlu.scala
                ├── TopTestFib.scala
                └── TypeDecodetest.scala
```

---

## Verification & Testing

Hawkeye Merl includes unit and integration testbenches built with `chiseltest` and `scalatest`.

### Unit Tests
* `ALUtest.scala`: 100-iteration randomized fuzzing test validating all 10 ALU operations against a Scala reference model.
* `AluControltest.scala`: Validates decoding across all combinations of `aluOp`, `funct3`, and `funct7`.
* `BranchControltest.scala`: Tests all 6 branch condition evaluations with edge cases (signed vs unsigned numbers).
* `RegisterFiletest.scala`: Verifies dual read ports, write enable functionality, and `x0` zero-register invariance.
* `PCtest.scala`: Validates sequential `+4` incrementing and target address branching.
* `ControlUnittest.scala`, `ControlDecodetest.scala`, `TypeDecodetest.scala`: Validate complete opcode decoding matrices.
* `ImmediateGen.scala`: Tests extraction and sign-extension for immediate formats.
* `InstructionMemtest.scala`: Validates memory loading and word addressing.

### Full-Program Integration Tests
* `TopTestFib.scala`: Executes `fibonacci.txt`, stepping through the full iterative algorithm. Verifies the loop execution and confirms computed values are written to data memory via `SW`.
* `TopTestAll.scala`: Executes `alltypes.txt` to verify sequential instructions across all supported formats, plus dedicated tests for `bgeu.txt` and `jal.txt`.
* `TopTestAlu.scala`: Executes `program.txt` verifying end-to-end arithmetic and logic operations in the full datapath.

---

## Getting Started

### Prerequisites

* Java Development Kit (JDK) 8, 11, or 17
* sbt (version 1.5+ recommended) or Mill
* Scala 2.12.13
* Chisel 3.4.3

### Running Tests

Execute the full test suite with SBT:

sbt test


To run a specific test suite:

```bash
# Run the Fibonacci program integration test
sbt "testOnly Hawkeye.TopTestFib"

# Run the comprehensive instruction suite test
sbt "testOnly Hawkeye.TopTestAll"

# Run the ALU unit test suite
sbt "testOnly Hawkeye.ALUtest"


---

## Acknowledgments

* **Institution**: Micro Electronics Research Lab (MERL), UIT University (UITU)
* **Course Instructor**: Sir Talha Ahmed
* **Course Context**: Research-oriented and hands-on computer architecture curriculum focusing on RISC-V digital design with Chisel/Scala.