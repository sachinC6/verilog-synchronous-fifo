# Synchronous FIFO Buffer using Verilog HDL

A parameterized **Synchronous FIFO (First-In, First-Out) Buffer** implemented using Verilog HDL. This project demonstrates fundamental RTL design concepts, including memory management, read/write pointer control, FIFO status detection, and self-checking testbench verification.

## Project Overview

A FIFO is a memory structure that stores data in sequential order. The first data written into the FIFO is the first data read out.

This project implements a single-clock FIFO with configurable data width and depth. It uses read and write pointers along with an occupancy counter to manage stored data and generate status flags.

## Design Specifications

| Parameter | Description |
|---|---|
| Design Type | Synchronous FIFO |
| HDL | Verilog |
| Data Width | 8 bits |
| FIFO Depth | 16 entries |
| Clock | Single clock |
| Reset | Synchronous, active-high |
| Write Control | `wr_en` |
| Read Control | `rd_en` |
| Status Flags | `full`, `empty` |
| Storage | Register-based memory |

## Key Features

- Parameterized data width and FIFO depth
- Single-clock synchronous operation
- Independent read and write enable signals
- Synchronous active-high reset
- Full and empty status flag generation
- Read and write pointer management
- FIFO occupancy tracking using a counter
- Protection against writing when the FIFO is full
- Protection against reading when the FIFO is empty
- Pointer wraparound functionality
- Simultaneous read and write support when permitted by FIFO status

## FIFO Architecture

The design consists of the following main blocks:

| Block | Function |
|---|---|
| Memory Array | Stores FIFO data |
| Write Pointer | Tracks the next write location |
| Read Pointer | Tracks the next read location |
| Occupancy Counter | Tracks the number of stored entries |
| Full Flag | Indicates that the FIFO has reached its capacity |
| Empty Flag | Indicates that the FIFO contains no valid entries |

## Repository Structure

```text
verilog-synchronous-fifo/
│
├── rtl/
│   └── synchronous_fifo.v
│
├── testbench/
│   └── fifo_tb.v
│
├── docs/
│   └── fifo_waveform.png
│
├── README.md
└── LICENSE
```

## Simulation and Verification

The design was simulated using **EDA Playground with Icarus Verilog 12.0**.

A self-checking testbench was developed to verify the following operations:

| Test Case | Expected Behaviour |
|---|---|
| Reset | FIFO becomes empty |
| Empty Read Protection | Read is rejected when FIFO is empty |
| Basic Write and Read | Data is read in FIFO order |
| Simultaneous Read/Write | Read and write occur together when permitted |
| Full Flag | Asserted when FIFO reaches capacity |
| Full Write Protection | Additional write is rejected |
| Empty Flag | Asserted after all entries are read |
| Pointer Wraparound | Read/write pointers wrap around correctly |

**Simulation Result:** All the above testbench checks passed in the reported simulation run.

## Simulation Waveform
The waveform below illustrates the FIFO control and data signals during simulation.
![Synchronous FIFO Simulation Waveform](docs/fifo_waveform.png)

## Waveform
![FIFO waveform](docs/waveform.png)

*Waveform captured using EPWave.*

## Tools and Technologies

- **Verilog HDL** – RTL design
- **EDA Playground** – Online HDL simulation environment
- **Icarus Verilog 12.0** – Verilog simulator
- **EPWave** – Simulation waveform viewer
- **Git & GitHub** – Version control and project hosting

## Concepts Practised

- Sequential logic design
- Memory-based FIFO implementation
- Read and write pointer management
- Counter-based occupancy tracking
- Full and empty condition detection
- Verilog testbench development
- Simulation-based functional verification
- Waveform analysis

## Future Improvements

- Add asynchronous FIFO implementation
- Extend verification with randomized test cases
- Add assertions for FIFO control conditions
- Explore FPGA synthesis and hardware implementation

## Author

**Sachin Chandra**

B.Tech Electronics Engineering  
VLSI Design & Technology

- GitHub: [sachinC6](https://github.com/sachinC6)
- Project Repository: [verilog-synchronous-fifo](https://github.com/sachinC6/verilog-synchronous-fifo)

---

*This is a learning project developed to practise Verilog RTL design and basic functional verification.*
