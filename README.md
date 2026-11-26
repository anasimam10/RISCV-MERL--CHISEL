# Hawkeye Merl

A 32-bit RISC-V (RV32I subset) processor implemented in Chisel (Scala). The project includes both a **single-cycle processor** and an extended **five-stage pipelined processor with a direct-mapped data cache**.

This project was developed as part of the hands-on, research-driven digital design and computer architecture curriculum offered at the **Micro Electronics Research Lab (MERL) at UIT University (UITU)**, under the instruction and mentorship of **Sir Talha Ahmed**. The course's practical, research-oriented methodology provided essential foundational knowledge for designing, implementing, and verifying this processor.

The processor supports instruction fetching, instruction decoding, register operations, arithmetic and logical operations, memory access, branch evaluation, and jump instructions. The pipelined implementation further introduces pipeline registers, hazard detection, data forwarding, and cache memory to improve processor performance.

---

## Architecture Overview

Hawkeye Merl contains two processor implementations:

1. **Single-Cycle Processor:** Executes each instruction in one clock cycle. Instruction fetch, decode, execution, memory access, and write-back are handled within the same cycle.
2. **Five-Stage Pipelined Processor:** Divides instruction execution into five stages, allowing multiple instructions to be processed simultaneously.

### 1. Single-Cycle Architecture

The original single-cycle processor implements a classic single-cycle microarchitecture. Instruction fetch, instruction decode, register fetch, ALU execution, data memory access, and register write-back execute within one clock cycle. The program counter is updated on each rising clock edge.

#### Datapath Schematic

![Hawkeye Merl RISC-V Datapath Schematic](<RISCV Logisim.png>)

#### Block Diagram

```text
                       +--------------------+
                       |   InstructionMem   |
                  +--->| (1024 x 32-bit ROM)|----+
                  |    +--------------------+    | instr[31:0]
                  |                              |
        +---------+--------+                     v
        |  Programcounter  |          +--------------------+
        |     (PC Reg)     |          |   Decode & Regs    |
        +------------------+          | - TypeDecode       |
                  ^                   | - ControlDecode    |
                  |                   | - ImmediateGen     |
                  |                   | - RegisterFile(32) |
                  |                   +--------------------+
                  |                              |
        +------------------------+               v
        |      NextPcSelect      |          +----------+
        | - PC + 4               |          | Operand  |
        | - PC + imm             |          |  A / B   |
        | - rs1 + imm (JALR)     |          +----------+
        +------------------------+               |
                  ^                              v
                  |                        +------------+
        +-----------------+                | ALU / Ctrl |
        |  BranchControl  |                +------------+
        |  (BEQ, BNE,     |                       |
        |   BLT, BGE,     |                       v
        |   BLTU, BGEU)   |                +--------------+
        +-----------------+                |  DataMemory  |
                                           | (4096 words) |
                                           +--------------+
                                                  |
                                                  v
                                           +--------------+
                                           |  Write-Back  |
                                           | (to RegFile) |
                                           +--------------+
```

### 2. Five-Stage Pipelined Architecture

The pipelined implementation divides instruction execution into five stages:

| Stage | Name | Function |
|---|---|---|
| IF | Instruction Fetch | Fetches instructions from instruction memory. |
| ID | Instruction Decode | Decodes instructions and reads register values. |
| EX | Execute | Performs ALU operations and calculates branch and jump targets. |
| MEM | Memory Access | Handles load and store operations through the data cache. |
| WB | Write Back | Writes results back into the register file. |

Pipeline registers transfer information between consecutive stages:

- **IF/ID:** Holds fetched instruction and its PC information.
- **ID/EX:** Holds decoded instruction information and register values.
- **EX/MEM:** Holds execution results and memory operation information.
- **MEM/WB:** Holds memory or ALU results for write-back.

Pipeline registers allow different instructions to occupy different stages simultaneously.

#### Pipeline Diagram

```text
       +-----------+    +-----------+    +-----------+
       |    IF     | -> |    ID     | -> |    EX     |
       |  Fetch    |    |  Decode   |    |  Execute  |
       +-----------+    +-----------+    +-----------+
              |                |                |
           IF/ID             ID/EX             EX/MEM
                                                 |
                                                 v
                                          +-----------+
                                          |    MEM    |
                                          |  Memory   |
                                          |  / Cache  |
                                          +-----------+
                                                 |
                                               MEM/WB
                                                 |
                                                 v
                                          +-----------+
                                          |    WB     |
                                          | Write Back|
                                          +-----------+
```

---

## Pipeline Hazard Handling

The pipelined processor includes hazard detection and data forwarding mechanisms to maintain correct instruction execution.

### Hazard Detection Unit

The Hazard Unit detects data dependencies between instructions.

- Detects load-use hazards.
- Generates pipeline stall signals when required.
- Prevents dependent instructions from using unavailable data.
- Helps maintain correct instruction execution.

### Forwarding Unit

The Forwarding Unit reduces unnecessary pipeline stalls by forwarding results from later pipeline stages to the Execute stage.

The forwarding paths include:

- EX/MEM to EX.
- MEM/WB to EX.

This allows dependent instructions to use previously calculated results without always waiting for them to be written back into the register file.

### Branch and Jump Handling

The processor supports branch and jump instructions using branch evaluation and next-PC selection logic.

When a branch or jump changes the program flow, the pipeline handles redirection and invalidates instructions that should not execute along the previous path.

---

## Memory Architecture

Hawkeye Merl follows a Harvard-style architecture, keeping instruction memory separate from data memory.

### Instruction Memory

- Capacity: 1024 × 32-bit words (4 KiB).
- Stores program instructions.
- Initialized from external hexadecimal instruction files.
- Uses word-aligned instruction addresses.

### Single-Cycle Data Memory

The original single-cycle implementation uses:

- Capacity: 4096 × 32-bit words (16 KiB).
- Read and write operations controlled by the processor.
- Word addressing using ALU address bits `[11:2]`.

### Pipelined Data Memory and Cache

The pipelined implementation uses a separate DataMemory module connected to the CacheController.

Instead of accessing main data memory directly for every load, the processor first checks the data cache.

The cache stores frequently accessed data so that subsequent accesses to the same cache block can be served without another main memory block read.

---

## Direct-Mapped Data Cache

A direct-mapped data cache has been integrated into the MEM stage of the pipelined processor.

The cache is organized into multiple lines, with each memory block mapped to a specific cache line.

### Cache Configuration

| Parameter | Value |
|---|---|
| Cache Mapping | Direct Mapped |
| Number of Cache Lines | 16 |
| Words per Block | 4 |
| Word Size | 32 bits |
| Word Size in Bytes | 4 bytes |
| Block Size | 16 bytes |
| Total Cache Data Capacity | 256 bytes |

Each cache block contains four consecutive 32-bit words.

### Cache Operation

**Cache Hit**

When the requested address is already available in the cache:

1. The cache checks the valid bit and tag.
2. If the tag matches, a cache hit is generated.
3. The requested word is returned to the processor.
4. Main memory block access is avoided.

**Cache Miss**

When the requested address is not available in the cache:

1. The CacheController detects a cache miss.
2. The requested address is saved.
3. The controller requests the corresponding block from DataMemory.
4. DataMemory returns four consecutive words.
5. The complete four-word block is loaded into the cache.
6. The requested word is returned to the processor.
7. The pipeline stalls while the cache miss is being handled.

For example, when a load instruction requests address `0`, the cache fetches the block containing:

| Word | Address |
|---|---|
| Word 0 | 0 |
| Word 1 | 4 |
| Word 2 | 8 |
| Word 3 | 12 |

Once the block is loaded, subsequent accesses to addresses `4`, `8`, and `12` can be served as cache hits, provided the block has not been replaced.

### Cache Controller

The CacheController manages communication between the processor, DirectMappedCache, and DataMemory.

Its responsibilities include:

- Receiving load and store requests from the processor.
- Checking cache hit and miss conditions.
- Requesting data blocks from main memory on a miss.
- Controlling cache block updates.
- Returning requested data to the processor.
- Generating stall signals during cache misses.

### Cache Data Memory

The DataMemory module acts as the main data memory for the cache subsystem.

It provides:

- Read operations for retrieving cache blocks.
- Write operations for storing data.
- Four-word block transfers to the cache.
- A response-valid signal to indicate completion of a memory read.

### Cache Architecture Diagram

```text
                +----------------------+
                |     Pipelined CPU    |
                |                      |
                |       EX/MEM         |
                +----------+-----------+
                           |
                           v
                +----------------------+
                |    CacheController   |
                |                      |
                | - Hit / Miss Control |
                | - Memory Requests    |
                | - Pipeline Stall     |
                +----------+-----------+
                           |
                +----------+-----------+
                |                      |
                v                      v
       +------------------+    +------------------+
       | DirectMappedCache|    |    DataMemory    |
       |                  |    |                  |
       | - Valid Bits     |    | - Main Memory    |
       | - Tags           |    | - Read / Write   |
       | - Cache Blocks   |    | - Block Transfer |
       +------------------+    +------------------+
                |
                v
       +----------------------+
       |       MEM/WB         |
       |  Data to Write Back  |
       +----------------------+
```

---

## Module Breakdown

The core logic resides in `src/main/scala/Hawkeye`.

### Original Single-Cycle Modules

| Module | File | Description |
|---|---|---|
| Top | `Top.scala` | Top-level single-cycle processor connecting the datapath, control units, instruction memory, and data memory. |
| Programcounter | `Programcounter.scala` | 32-bit program counter register. Increments by 4 sequentially or loads target addresses during branches and jumps. |
| InstructionMem | `InstructionMem.scala` | 4 KiB instruction ROM (1024 × 32-bit words) initialized from external hex files. |
| TypeDecode | `TypeDecode.scala` | Decodes the instruction opcode to identify instruction formats. |
| ControlUnit | `ControlUnit.scala` | High-level control entity wrapping instruction decoding. |
| ControlDecode | `ControlDecode.scala` | Translates decoded instruction types into datapath control signals. |
| RegisterFile | `RegisterFile.scala` | 32 general-purpose 32-bit registers with two asynchronous read ports and one synchronous write port. Register `x0` is hardwired to zero. |
| ImmediateGen | `ImmediateGen.scala` | Extracts and sign-extends immediate values for I, S, B, U, and J instruction formats. |
| ImmediateSelect | `ImmediateSelect.scala` | Selects the immediate format control encoding. |
| OperandA | `OperandA.scala` | Selects ALU Operand A from the register value, PC, or zero. |
| OperandB | `OperandB.scala` | Selects ALU Operand B from the second register value or immediate. |
| AluControl | `AluControl.scala` | Generates ALU operation codes using `aluOp`, `funct3`, and `funct7`. |
| ALU | `ALU.scala` | 32-bit arithmetic logic unit implementing 10 operations. |
| AluOp | `AluOp.scala` | Defines ALU operation constants, instruction masks, and configuration. |
| BranchControl | `BranchControl.scala` | Evaluates branch conditions using signed and unsigned comparisons. |
| NextPcSelect | `NextPcSelect.scala` | Selects the next PC source: sequential PC, branch/jump target, or JALR target. |

### Pipelined Processor and Cache Modules

| Module | File | Description |
|---|---|---|
| PipelinedTop | `PipelinedTop.scala` | Top-level five-stage pipelined processor. Connects pipeline registers, control logic, forwarding, hazard detection, and data cache. |
| PipelinedTopgtk | `PipelinedTopgtk.scala` | Pipelined processor variant with debug signals for observing pipeline operation and testing. |
| ForwardingUnit | `ForwardingUnit.scala` | Detects data dependencies and selects forwarded values for the Execute stage. |
| HazardUnit | `HazardUnit.scala` | Detects pipeline hazards and generates stall control signals. |
| CacheConfig | `CacheConfig.scala` | Contains cache configuration parameters, including cache lines, block size, and memory dimensions. |
| DirectMappedCache | `DirectMappedCache.scala` | Implements direct-mapped cache storage, valid bits, tags, hit detection, and block filling. |
| CacheController | `CacheController.scala` | Controls CPU cache requests, hit/miss handling, memory requests, block filling, and pipeline stalls. |
| DataMemory | `DataMemory.scala` | Implements the main data memory used by the cache subsystem. |

---

## Instruction Set Support (RV32I Subset)

The processor supports the following RV32I base integer instructions:

**R-Type Instructions**

`ADD`, `SUB`, `SLL`, `SLT`, `SLTU`, `XOR`, `SRL`, `SRA`, `OR`, `AND`

**I-Type Arithmetic and Logic Instructions**

`ADDI`, `SLTI`, `SLTIU`, `XORI`, `ORI`, `ANDI`, `SLLI`, `SRLI`, `SRAI`

**Memory Access Instructions**

`LW`, `SW`

**Branch Instructions**

`BEQ`, `BNE`, `BLT`, `BGE`, `BLTU`, `BGEU`

**Jump Instructions**

`JAL`, `JALR`

**Upper Immediate Instructions**

`LUI`, `AUIPC`

---

## Repository Structure

```text
├── build.sbt
├── build.sc
├── project/
│   └── build.properties
├── RISCV Logisim.png
├── src/
│   ├── main/
│   │   ├── resources/
│   │   │   └── Inst.txt
│   │   └── scala/
│   │       └── Hawkeye/
│   │           ├── ALU.scala
│   │           ├── AluControl.scala
│   │           ├── AluOp.scala
│   │           ├── BranchControl.scala
│   │           ├── CacheConfig.scala
│   │           ├── CacheController.scala
│   │           ├── ControlDecode.scala
│   │           ├── ControlUnit.scala
│   │           ├── DataMemory.scala
│   │           ├── DirectMappedCache.scala
│   │           ├── ForwardingUnit.scala
│   │           ├── HazardUnit.scala
│   │           ├── ImmediateGen.scala
│   │           ├── ImmediateSelect.scala
│   │           ├── InstructionMem.scala
│   │           ├── NextPcSelect.scala
│   │           ├── OperandA.scala
│   │           ├── OperandB.scala
│   │           ├── Programcounter.scala
│   │           ├── RegisterFile.scala
│   │           ├── Top.scala
│   │           ├── PipelinedTop.scala
│   │           ├── PipelinedTopgtk.scala
│   │           └── TypeDecode.scala
│   └── test/
│       ├── resources/
│       │   ├── alltypes.txt
│       │   ├── bgeu.txt
│       │   ├── cache_program.txt
│       │   ├── fibonacci.txt
│       │   ├── jal.txt
│       │   └── program.txt
│       └── scala/
│           └── Hawkeye/
│               ├── ALUtest.scala
│               ├── AluControltest.scala
│               ├── BranchControltest.scala
│               ├── CacheControllerTest.scala
│               ├── CachePipelineTest.scala
│               ├── ControlDecodetest.scala
│               ├── ControlUnittest.scala
│               ├── DataMemoryTest.scala
│               ├── DirectMappedCacheTest.scala
│               ├── ImmediateGen.scala
│               ├── InstructionMemtest.scala
│               ├── PCtest.scala
│               ├── RegisterFiletest.scala
│               ├── TopTestAll.scala
│               ├── TopTestAlu.scala
│               ├── TopTestFib.scala
│               └── TypeDecodetest.scala
```

---

## Verification and Testing

Hawkeye Merl includes unit and integration testbenches built with `chiseltest` and `scalatest`.

### Single-Cycle Unit Tests

| Test File | Purpose |
|---|---|
| `ALUtest.scala` | Validates the ALU operations against expected results. |
| `AluControltest.scala` | Validates ALU control decoding using `aluOp`, `funct3`, and `funct7`. |
| `BranchControltest.scala` | Tests all six branch conditions with signed and unsigned comparisons. |
| `RegisterFiletest.scala` | Verifies register read/write operations and `x0` zero-register behavior. |
| `PCtest.scala` | Validates sequential PC incrementing and target address selection. |
| `ControlUnittest.scala` | Tests the control unit. |
| `ControlDecodetest.scala` | Tests control signal generation. |
| `TypeDecodetest.scala` | Tests instruction type decoding. |
| `ImmediateGen.scala` | Tests immediate extraction and sign extension. |
| `InstructionMemtest.scala` | Tests instruction memory loading and word addressing. |

### Single-Cycle Integration Tests

| Test File | Purpose |
|---|---|
| `TopTestFib.scala` | Executes the Fibonacci program and checks the processor's operation. |
| `TopTestAll.scala` | Tests multiple instruction formats and program execution. |
| `TopTestAlu.scala` | Tests arithmetic and logical operations through the full datapath. |

### Cache and Pipeline Tests

| Test File | Purpose |
|---|---|
| `DirectMappedCacheTest.scala` | Tests cache storage, tag matching, hit detection, and block filling. |
| `DataMemoryTest.scala` | Tests main memory read and write operations. |
| `CacheControllerTest.scala` | Tests cache controller requests, hit/miss handling, and memory responses. |
| `CachePipelineTest.scala` | Tests cache integration with the pipelined processor, including cache misses, pipeline stalls, forwarding, and load-use hazards. |

The cache test program is located at:

`src/test/resources/cache_program.txt`

---
**Test Status:** All unit and integration tests passed successfully, covering the single-cycle processor, pipelined processor, hazard detection, forwarding, direct-mapped cache, cache controller, and data memory.

## Getting Started

### Prerequisites

- Java Development Kit (JDK) 8, 11, or 17
- sbt (version 1.5+ recommended) or Mill
- Scala 2.12.13
- Chisel 3.4.3

### Clone the Repository

```bash
git clone https://github.com/anasimam10/RISCV-MERL--CHISEL.git
cd RISCV-MERL--CHISEL
```

### Run the Complete Test Suite

```bash
sbt test
```

### Run Individual Tests

**Single-cycle Fibonacci integration test**

```bash
sbt "testOnly Hawkeye.TopTestFib"
```

**Comprehensive instruction suite**

```bash
sbt "testOnly Hawkeye.TopTestAll"
```

**ALU unit test**

```bash
sbt "testOnly Hawkeye.ALUtest"
```

**Direct-mapped cache test**

```bash
sbt "testOnly Hawkeye.DirectMappedCacheTest"
```

**Data memory test**

```bash
sbt "testOnly Hawkeye.DataMemoryTest"
```

**Cache controller test**

```bash
sbt "testOnly Hawkeye.CacheControllerTest"
```

**Pipelined processor and cache integration test**

```bash
sbt "testOnly Hawkeye.CachePipelineTest"
```

---

## Acknowledgments

- **Institution:** Micro Electronics Research Lab (MERL), UIT University (UITU)
- **Course Instructor:** Sir Talha Ahmed
- **Course Context:** Research-oriented and hands-on computer architecture curriculum focusing on RISC-V digital design with Chisel and Scala.

---
