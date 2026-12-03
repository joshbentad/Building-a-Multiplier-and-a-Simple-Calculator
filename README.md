# Lab 1 – Building a Multiplier and a Simple Calculator

**Target Board:** Digilent Nexys A7-100T  
**Toolchain:** Xilinx Vivado  

## Overview
This project implements a 4-bit unsigned carry-save array multiplier (`csa_multiplier`) in Verilog, verifies its functionality through behavioral simulation (`csa_multiplier_tb`), and integrates it with a 4-bit adder/subtractor (`adder_subtractor`) behind an 8-bit 2-to-1 multiplexer (`mux_2x1_8bit`) to create a simple hardware calculator (`simple_calc`) deployed on the Nexys A7-100T FPGA.

---

## Architecture & Module Hierarchy

### Part 1: 4-Bit Carry-Save Array Multiplier
* **`mq_4bit`**: Generates a 4-bit partial product by bitwise ANDing the 4-bit multiplicand `m` with a single multiplier bit `q` (`m & {4{q}}`).
* **`csa_multiplier`**: Multiplies two 4-bit unsigned inputs (`m` and `q`) to produce an 8-bit product (`p`).
  * Instantiates four `mq_4bit` blocks to form partial product rows `mq0` through `mq3`.
  * Uses twelve `full_adder` modules arranged in two carry-save rows (passing sums vertically and carries diagonally down-left) followed by a final ripple-carry row to compute `p[7:0]`.

### Part 2: FPGA Calculator (`simple_calc`)
Combines arithmetic and multiplication units under the control of a 2-bit operation selector (`op_sel`):
* **`adder_subtractor` (4-bit)**: Computes `x + y` when `add_n = 0` (`op_sel = 00`) and `x - y` via two's complement (`x + ~y + 1`) when `add_n = 1` (`op_sel = 01`). Outputs a 4-bit sum/difference, `carry_out`, and signed `overflow`.
* **`csa_multiplier` (4-bit)**: Computes the 8-bit product `x * y` when `op_sel = 1x`.
* **`mux_2x1_8bit`**: Selects between the zero-extended 8-bit adder/subtractor output (`{4'b0000, sum}`) and the 8-bit multiplier output (`product`) using `op_sel[1]`.

---

## Board I/O Mapping (Nexys A7-100T)

| Signal | Direction | Board I/O | Description |
| :--- | :--- | :--- | :--- |
| `X[3:0]` | Input | `SW3 – SW0` | 4-bit operand X |
| `Y[3:0]` | Input | `SW7 – SW4` | 4-bit operand Y |
| `op_sel[1:0]` | Input | `SW15 – SW14` | `00`: Add, `01`: Subtract, `1x`: Multiply |
| `result[7:0]` | Output | `LED7 – LED0` | 8-bit calculation result |
| `carry_out` | Output | `LED14` | Carry-out / borrow flag from adder/subtractor |
| `overflow` | Output | `LED15` | Signed two's-complement overflow flag |

---

## Verification & Results

### 1. Behavioral Simulation (`csa_multiplier_tb`)
The multiplier was verified in Vivado Behavioral Simulation with `m`, `q`, and `p` formatted in **Unsigned Decimal** radix across the required test vectors (spaced 10 ns apart):

| `m` (Decimal) | `q` (Decimal) | Expected `p` | Simulated `p` | Status |
| :---: | :---: | :---: | :---: | :---: |
| 0 | 10 | 0 | 0 | Pass |
| 5 | 5 | 25 | 25 | Pass |
| 9 | 5 | 45 | 45 | Pass |
| 12 | 13 | 156 | 156 | Pass |
| 15 | 10 | 150 | 150 | Pass |

---

### 2. Hardware Demonstration (`simple_calc`)
The synthesized design was programmed onto the Nexys A7-100T and tested across all three operating modes:
* **Addition (`op_sel = 00`):** Verified standard sums on `LED[7:0]` and confirmed `carry_out` (`LED14`) asserts when `X + Y > 15`.
* **Subtraction (`op_sel = 01`):** Verified standard differences as well as negative two's-complement results when `X < Y`, observing `carry_out` (`LED14`) and signed `overflow` (`LED15`) behavior.
* **Multiplication (`op_sel = 10` / `11`):** Verified full 8-bit unsigned products across `LED[7:0]`.

---

## Repository Contents
* `half_adder.v` / `full_adder.v` / `rca_nbit.v` / `adder_subtractor.v` – Starter arithmetic modules
* `mq_4bit.v` – 4-bit partial product generator
* `csa_multiplier.v` – 4×4 carry-save array multiplier
* `csa_multiplier_tb.v` – Simulation testbench for `csa_multiplier`
* `mux_2x1_8bit.v` – 8-bit 2-to-1 multiplexer
* `simple_calc.v` – Top-level calculator module
* `Nexys-A7-100T-Master.xdc` – Pin constraints file for the Nexys A7-100T
