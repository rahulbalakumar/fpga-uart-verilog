# UART Implementation in FPGA
### EN2111 Electronic Circuit Design Assignment

A complete UART (Universal Asynchronous Receiver Transmitter) implementation in Verilog, simulated using Icarus Verilog and implemented on an Altera Cyclone IV DE0-Nano FPGA board.

---

## Table of Contents
- [Overview](#overview)
- [Repository Structure](#repository-structure)
- [UART Protocol](#uart-protocol)
- [Hardware](#hardware)
- [Simulation](#simulation)
- [FPGA Implementation](#fpga-implementation)
- [Two FPGA Communication](#two-fpga-communication)
- [Credits](#credits)

---

## Overview

This project implements a full UART transceiver with:
- Configurable baud rate via prescale input
- 8x oversampling for noise immunity
- AXI4-Stream interface
- Frame error and overrun error detection
- 7 segment display output for received data

---

## Repository Structure

```
uart-fpga/
├── rtl/
│   ├── uart.v                  # Top level UART module
│   ├── uart_tx.v               # UART Transmitter
│   ├── uart_rx.v               # UART Receiver
│   ├── uart_top_loopback.v     # Single FPGA loopback test
│   ├── uart_top_two_fpga.v     # Two FPGA communication
│   └── seg7_decoder.v          # 7 Segment display decoder
├── sim/
│   └── uart_tb.v               # Testbench
├── report/
│   ├── uart_report.pdf         # Assignment report
│   └── uart_report.tex         # LaTeX source
└── README.md
```

---

## UART Protocol

### Frame Structure
```
 _____      ___________________________________________      _____
      |    |                                           |    |
      |    | D0 | D1 | D2 | D3 | D4 | D5 | D6 | D7   |    |
      |____|                                           |____|

IDLE  START        8 DATA BITS (LSB first)             STOP  IDLE
 (1)   (0)                                              (1)   (1)
```

### Timing (9600 Baud, 50MHz Clock)
| Parameter | Value |
|---|---|
| Clock Frequency | 50 MHz |
| Baud Rate | 9600 |
| Cycles per bit | 5208 |
| Bit period | 104.17 µs |
| Frame duration | ~8.33 ms |
| Oversampling | 8x |
| Prescale value | 5208 |

---

## Hardware

### Board
- **Altera Cyclone IV EP4CE22F17C6N** (DE0-Nano)

### Pin Assignments
| Signal | FPGA Pin | Description |
|---|---|---|
| CLOCK_50 | PIN_R8 | 50MHz onboard clock |
| KEY[0] | PIN_J15 | Transmit trigger |
| KEY[1] | PIN_E1 | Reset |
| SW[0] | PIN_M1 | Data bit 0 |
| SW[1] | PIN_T8 | Data bit 1 |
| SW[2] | PIN_B9 | Data bit 2 |
| SW[3] | PIN_M15 | Data bit 3 |
| LED[0] | PIN_A15 | Status LED 0 |
| LED[1] | PIN_A13 | Status LED 1 |
| LED[2] | PIN_B13 | Status LED 2 |
| LED[3] | PIN_A11 | Status LED 3 |
| LED[4] | PIN_D1 | Status LED 4 |
| LED[5] | PIN_F3 | Status LED 5 |
| LED[6] | PIN_B1 | Status LED 6 |
| LED[7] | PIN_L3 | Status LED 7 |

> HEX0 and HEX1 are connected via GPIO headers. Assign GPIO pins in Quartus Pin Planner based on your physical connections.

---

## Simulation

### Requirements
- [Icarus Verilog](http://bleyer.org/icarus/)
- [GTKWave](https://gtkwave.sourceforge.net/)

### Running the Simulation

**Step 1 — Compile:**
```bash
iverilog -o uart_sim.vvp sim/uart_tb.v rtl/uart.v rtl/uart_tx.v rtl/uart_rx.v
```

**Step 2 — Run:**
```bash
vvp uart_sim.vvp
```

Expected output:
```
Expected: 10101010, Got: 10101010
```

**Step 3 — View Waveform:**
```bash
gtkwave uart_wave.vcd
```

### Testbench Details
- Sends `0xAA` (`10101010`) via loopback
- Verifies received data matches transmitted data
- Captures waveform to `uart_wave.vcd`
- Prescale = 5208 (9600 baud at 50MHz)

---

## FPGA Implementation

### Single Board (Loopback Test)
Use `rtl/uart_top_loopback.v` — TX is connected directly to RX internally.

**How to use:**
1. Set DIP switches to desired 4-bit value (e.g. `0101`)
2. Press KEY[0] to transmit
3. 7 segment displays show received hex value

**Example:**
```
SW = 0101  →  tx_data = 0x05  →  HEX1=0, HEX0=5
```

### Quartus Setup
1. Create new project with `uart_top` as top level entity
2. Add all RTL files
3. Create SDC constraints file:
```tcl
create_clock -period 20.000 -name CLOCK_50 [get_ports CLOCK_50]
derive_pll_clocks
derive_clock_uncertainty
```
4. Assign pins in Pin Planner
5. Compile and program

---

## Two FPGA Communication

Use `rtl/uart_top_two_fpga.v` for communicating between two FPGA boards.

### Physical Connections
```
Board A                    Board B
───────                    ───────
txd pin  ────────────────→ rxd pin
rxd pin  ←──────────────── txd pin
GND pin  ─────────────────  GND pin
```

> ⚠️ Common ground is essential for correct signal levels!

### How to Test
1. Program both FPGAs with `uart_top_two_fpga.v`
2. Connect TX→RX, RX→TX and GND between boards
3. Board A: set switches and press KEY[0]
4. Board B: 7 segment display shows received value
5. Repeat in reverse direction

### Requirements
- Both boards must use the **same prescale value (5208)**
- Both boards must share **common ground**
- TX of one board connects to RX of the other

---

## AXI4-Stream Interface

| Signal | Direction | Description |
|---|---|---|
| s_axis_tdata[7:0] | Input | Parallel data to transmit |
| s_axis_tvalid | Input | Data valid flag |
| s_axis_tready | Output | Transmitter ready flag |
| m_axis_tdata[7:0] | Output | Received parallel data |
| m_axis_tvalid | Output | Received data valid flag |
| m_axis_tready | Input | System ready to accept data |

---

## Error Detection

| Error | Description |
|---|---|
| `rx_frame_error` | Stop bit was LOW instead of HIGH |
| `rx_overrun_error` | New byte arrived before previous was read |

---

## Credits

The core UART RTL files (`uart.v`, `uart_tx.v`, `uart_rx.v`) are sourced from:

- **Author:** Alex Forencich
- **Repository:** [verilog-uart](https://github.com/alexforencich/verilog-uart)
- **License:** MIT

The following files were developed as part of this assignment:
- `uart_top_loopback.v` — Single FPGA loopback wrapper
- `uart_top_two_fpga.v` — Two FPGA communication wrapper
- `seg7_decoder.v` — 7 segment display decoder
- `uart_tb.v` — Simulation testbench

---

*EN2111 Electronic Circuit Design — UART Assignment*
