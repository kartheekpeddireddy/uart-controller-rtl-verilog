# UART Transmitter Design and Verification using Verilog HDL

![HDL](https://img.shields.io/badge/HDL-Verilog-blue)
![Simulation](https://img.shields.io/badge/Simulation-Icarus%20Verilog-green)
![Verification](https://img.shields.io/badge/Verification-Self--Checking%20Testbench-success)
![Status](https://img.shields.io/badge/Status-TX%20Verified-brightgreen)

## 1. Project Overview

This project implements an 8-bit UART (Universal Asynchronous Receiver Transmitter) transmitter using Verilog HDL.

The design converts parallel input data into a serial data stream using a Finite State Machine (FSM), an 8-bit shift register and a baud-rate counter.

The project focuses on RTL design, functional verification, timing verification and simulation waveform analysis.

The transmitter is developed and verified using Icarus Verilog and GTKWave.

## 2. Design Specifications

| Parameter | Configuration |
|---|---|
| HDL | Verilog |
| Default clock frequency | 50 MHz |
| Default baud rate | 9600 |
| Data width | 8 bits |
| Start bits | 1 |
| Stop bits | 1 |
| Parity | None |
| Frame format | 8N1 |
| Transmission order | LSB first |
| Reset | Synchronous, active HIGH |

The clock frequency and baud rate are configurable through Verilog parameters.

## 3. UART Frame Format

This project uses the 8N1 UART frame format.

Each frame contains:

- 1 start bit (logic 0)
- 8 data bits (LSB first)
- No parity bit
- 1 stop bit (logic 1)

Total frame length: 10 bits.

## 4. Design Architecture

The UART transmitter consists of four FSM states.

| State | Function |
|---|---|
| IDLE | Waits for a transmission request |
| START | Transmits the start bit |
| DATA | Transmits eight data bits, LSB first |
| STOP | Transmits the stop bit and completes the frame |

### Internal Components

- **FSM Controller:** Controls the transmission sequence.
- **Baud-rate Counter:** Controls the duration of each transmitted bit.
- **Shift Register:** Converts parallel input data into serial output.
- **Bit Counter:** Tracks the eight transmitted data bits.

### Architecture Flow

```text
       Parallel Data Input
               |
               v
        8-bit Shift Register
               |
               v
         FSM Controller
               |
               v
          UART TX Output
               ^
               |
        Baud-rate Counter
```

## 5. Module Interface

| Signal | Direction | Description |
|---|---|---|
| clk | Input | System clock |
| rst | Input | Synchronous active-high reset |
| tx_start | Input | Transmission request |
| tx_data[7:0] | Input | 8-bit parallel input |
| tx | Output | Serial transmission output |
| tx_busy | Output | Indicates active transmission |
| tx_done | Output | One-clock-cycle completion pulse |

## 6. Verification and Testing

The transmitter was simulated using Icarus Verilog.

### Functional Test Cases

| Input | Test objective |
|---|---|
| 8'h55 | Alternating bit pattern |
| 8'hA3 | Mixed bit pattern |
| 8'hFF | All bits HIGH |
| 8'h00 | All bits LOW |
| 8'h12 | Consecutive transmission |
| 8'h34 | Consecutive transmission |
| 8'hAB | Consecutive transmission |
| 8'hCD | Consecutive transmission |
| 8'hA5 | Reset during transmission |
| 8'h3C | Transmission after reset recovery |

### Additional Verification

- Start-bit verification
- Eight data-bit verification
- Stop-bit verification
- TX busy signal verification
- TX completion pulse verification
- Reset during active transmission
- Recovery after reset
- UART bit-duration verification

### Timing Verification

The accelerated simulation configuration uses:

| Parameter | Value |
|---|---:|
| Clock frequency | 100 MHz |
| Baud rate | 10 MHz |
| Clock period | 10 ns |
| Clock cycles per bit | 10 |
| Bit duration | 100 ns |

The timing testbench checks the transmission intervals and stop-bit duration.

**Recorded development results:** Functional multi-pattern, reset-recovery and timing simulations passed.

## 7. Simulation Tools

| Tool | Purpose |
|---|---|
| Antigravity IDE | RTL development |
| Icarus Verilog | Verilog compilation and simulation |
| VVP | Simulation runtime |
| GTKWave | Waveform analysis |
| Git | Version control |
| GitHub | Source-code hosting |

## 8. Repository Structure

```text
uart-controller-rtl-verilog/
│
├── rtl/
│   └── uart_tx.v
│
├── testbench/
│   ├── tb_uart_tx.v
│   └── tb_uart_tx_timing.v
│
├── docs/
│   └── waveforms/
│
├── simulation/
│   └── waveforms/
│
├── README.md
└── .gitignore
```

## 9. Running the Simulation

Compile the functional testbench:

```powershell
iverilog -g2012 -Wall -s tb_uart_tx -o simulation/tb_uart_tx.vvp rtl/uart_tx.v testbench/tb_uart_tx.v
```

Run the simulation:

```powershell
vvp simulation/tb_uart_tx.vvp
```

Compile the timing testbench:

```powershell
iverilog -g2012 -Wall -s tb_uart_tx_timing -o simulation/tb_uart_tx_timing.vvp rtl/uart_tx.v testbench/tb_uart_tx_timing.v
```

Run the timing simulation:

```powershell
vvp simulation/tb_uart_tx_timing.vvp
```

Open the waveform:

```powershell
gtkwave simulation/uart_tx_timing.vcd
```

## 10. Simulation Evidence

Waveform backups are maintained under:

```text
simulation/waveforms/
```

The VCD files contain simulation signal information and can be opened using GTKWave.

A waveform screenshot can also be included here after saving it under `docs/waveforms/`.

## 11. Future Enhancements

- UART receiver implementation
- Complete UART TX/RX loopback verification
- Configurable parity generation and checking
- Configurable stop-bit length
- Additional corner-case testing
- FPGA implementation and hardware validation

## 12. Project Status

**UART Transmitter RTL implementation completed. Initial functional and timing verification completed in simulation.**

Receiver implementation and FPGA hardware validation are planned future enhancements.

---

Developed as an ECE / VLSI digital-design and verification project.