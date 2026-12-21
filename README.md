# Low-Power 8-bit ALU Design and PPA Analysis

![Verilog](https://img.shields.io/badge/HDL-Verilog-blue)
![Vivado](https://img.shields.io/badge/EDA-Vivado_2025.2-orange)
![FPGA](https://img.shields.io/badge/FPGA-Artix--7-green)
![Verification](https://img.shields.io/badge/Verification-3000_Checks_Passed-brightgreen)
![Timing](https://img.shields.io/badge/Timing-80_MHz-success)

## 1. Project Overview

This project presents the design, functional verification and FPGA implementation of a low-power 8-bit Arithmetic Logic Unit (ALU) using Verilog HDL.

The primary objective is to reduce unnecessary switching activity during idle operation using operand isolation and clock enable techniques.

A conventional baseline ALU and an optimized low-power ALU are evaluated under identical workloads to study Power, Performance and Area (PPA) trade-offs.

### Key Achievements

| Metric | Result |
|---|---|
| Supported ALU operations | 10 |
| Comparative verification cycles | 3,000 |
| Functional mismatches | 0 |
| Maximum selected core switching reduction | 89.5% |
| Estimated post-route dynamic power reduction | Up to 7.1% |
| Timing closure | 80 MHz |
| FPGA target | Artix-7 |

## 2. Problem Statement

In conventional digital circuits, combinational logic can continue switching whenever its inputs change, even when its output is not required.

These unnecessary transitions contribute to dynamic power consumption.

The optimized architecture uses operand isolation to prevent changing input data from propagating into the ALU core during idle operation.

## 3. System Architecture

### Baseline ALU

```mermaid
flowchart TD
    A["Inputs A, B, Opcode"] --> B["Combinational ALU"]
    B --> C["Output Registers"]
    E["Clock, Reset, Enable"] --> C
    C --> D["Result and Status Flags"]
```

### Optimized Low-Power ALU

```mermaid
flowchart TD
    A["Inputs A, B, Opcode"] --> B["Operand Isolation"]
    E["Enable"] --> B
    B --> C["Combinational ALU"]
    C --> D["Output Registers"]
    E --> D
    F["Clock and Reset"] --> D
    D --> G["Result and Status Flags"]
```

Both architectures use the same ALU core and registered output interface. The optimized architecture additionally isolates the operands and opcode when the enable signal is inactive.

## 4. Supported Operations

| Opcode | Operation |
|---|---|
| 0000 | Addition |
| 0001 | Subtraction |
| 0010 | Bitwise AND |
| 0011 | Bitwise OR |
| 0100 | Bitwise XOR |
| 0101 | Bitwise NOT |
| 0110 | Logical Left Shift |
| 0111 | Logical Right Shift |
| 1000 | Increment |
| 1001 | Decrement |

### Status Flags

- Carry Flag
- Zero Flag
- Negative Flag
- Signed Overflow Flag

## 5. Low-Power Design Techniques

### Operand Isolation

The input operands and opcode are masked using the enable signal.

```verilog
A_iso = A & {8{enable}};
B_iso = B & {8{enable}};
opcode_iso = opcode & {4{enable}};
```

When enable is high, the ALU operates normally.

When enable is low, the isolated inputs remain constant, suppressing unnecessary switching inside the combinational ALU.

### Clock Enable

The output registers update only when enable is asserted.

When enable is inactive, the previous output and status flags are retained.

This design uses synchronous clock enable rather than physically gating the clock signal.

### Dynamic Power Principle

Dynamic power depends on switching activity, capacitance, supply voltage and operating frequency.

P_dynamic = alpha × C × V² × f

Operand isolation primarily targets the switching activity factor (alpha).

## 6. Functional Verification

The design was verified using individual ALU testbenches and a common comparative testbench.

The comparative testbench applies identical operands, opcodes, clock, reset and enable signals to both architectures.

Three workloads were evaluated:

- 10% active and 90% idle
- 50% active and 50% idle
- 100% active

Each workload contains 1,000 test cycles.

### Verification Results

- Total comparative checks: 3,000
- Output mismatches: 0
- Verification status: PASS

![Comparative Verification](images/alu_comparison_results.png)

### Low-Power ALU Waveform

![Low-Power ALU Waveform](images/low_power_alu_waveform.png)

The waveform demonstrates normal ALU operation when enabled and output retention when disabled.

## 7. Switching Activity Analysis

Switching activity was captured using Switching Activity Interchange Format (SAIF) files generated through behavioral simulation.

The following results represent aggregate bit transitions across selected ALU core signals: operands A and B, opcode and combinational result.

| Workload | Baseline Toggles | Optimized Toggles | Reduction |
|---|---:|---:|---:|
| 10% active | 15,768 | 1,656 | 89.50% |
| 50% active | 15,812 | 7,930 | 49.85% |
| 100% active | 15,733 | 15,732 | Approximately 0% |

Operand isolation provides the greatest benefit when the circuit spends a significant portion of its operating time in the idle state.

## 8. FPGA Implementation

Both architectures were synthesized, placed and routed using Xilinx Vivado.

| Parameter | Configuration |
|---|---|
| FPGA family | Artix-7 |
| Target device | xc7a35tcpg236-1 |
| HDL | Verilog |
| EDA tool | Vivado 2025.2 |
| Clock frequency | 80 MHz |
| Clock period | 12.5 ns |
| Maximum I/O delay assumption | 2 ns |
| Minimum I/O delay assumption | 0 ns |

![Implemented Design](images/low_power_device.png)

## 9. Post-Route Power Analysis

Power estimation was performed using routed design checkpoints and workload-specific SAIF activity files.

### Dynamic Power Comparison

| Workload | Baseline | Low-Power | Estimated Reduction |
|---|---:|---:|---:|
| 10% active | 28 mW | 26 mW | 7.14% |
| 50% active | 31 mW | 30 mW | 3.23% |
| 100% active | 35 mW | 35 mW | 0% |

### Total On-Chip Power

| Workload | Baseline | Low-Power |
|---|---:|---:|
| 10% active | 98 mW | 96 mW |
| 50% active | 101 mW | 100 mW |
| 100% active | 105 mW | 105 mW |

### Baseline Power Report

![Baseline Power](images/baseline_idle_power.png)

### Optimized Power Report

![Low-Power Report](images/low_power_idle_power.png)

## 10. Static Timing Analysis

Both architectures achieved timing closure at 80 MHz.

| Timing Parameter | Baseline | Low-Power |
|---|---:|---:|
| Worst Negative Slack | +0.486 ns | +0.592 ns |
| Worst Hold Slack | +0.206 ns | +0.079 ns |
| Total Negative Slack | 0 ns | 0 ns |
| Failing Endpoints | 0 | 0 |
| Timing Status | PASS | PASS |

### Optimized ALU Timing Summary

![Timing Closure](images/low_power_timing.png)

The initial 100 MHz timing target was revised to 80 MHz after setup timing violations were observed under the assumed external interface constraints.

## 11. PPA Comparison

| Parameter | Baseline | Optimized |
|---|---:|---:|
| Dynamic Power (10% active) | 28 mW | 26 mW |
| Operating Clock Constraint | 80 MHz | 80 MHz |
| Logic LUTs | 60 | 71 |
| Flip-Flops | 12 | 12 |
| Timing Closure | PASS | PASS |

The optimized design introduces approximately 18.3% additional LUT overhead in exchange for reduced unnecessary switching.

This demonstrates the workload-dependent power-area trade-off associated with operand isolation.

## 12. Design Flow

```mermaid
flowchart TD
    A["Verilog RTL Design"] --> B["Functional Verification"]
    B --> C["Synthesis"]
    C --> D["Placement and Routing"]
    D --> E["Static Timing Analysis"]
    B --> F["SAIF Generation"]
    F --> G["Post-Route Power Estimation"]
    D --> G
    E --> H["PPA Comparison"]
    G --> H
```

## 13. Repository Structure

| Directory | Description |
|---|---|
| rtl/ | ALU core, baseline and optimized RTL |
| testbench/ | Functional and comparative testbenches |
| constraints/ | Clock and I/O timing constraints |
| reports/ | Power, timing and utilization reports |
| saif/ | Workload-specific switching activity files |
| images/ | Simulation and implementation screenshots |

## 14. How to Reproduce

1. Create a new RTL project in Vivado.
2. Select the Artix-7 xc7a35tcpg236-1 device.
3. Add the Verilog files from the rtl directory.
4. Add the simulation files from the testbench directory.
5. Set alu_compare_tb as the simulation top.
6. Run behavioral simulation and verify the comparison results.
7. Add clk.xdc from the constraints directory.
8. Set alu_8bit_baseline as the design top.
9. Run synthesis and implementation.
10. Import the corresponding baseline SAIF file using read_saif with the appropriate strip_path.
11. Generate utilization, timing and power reports.
12. Repeat the implementation and analysis for alu_8bit_lp using the corresponding optimized SAIF files.
13. Compare the results under identical workloads and constraints.

Example Tcl commands for the implemented baseline design:

```tcl
read_saif -strip_path alu_8bit_baseline baseline_idle_80mhz_isolated.saif
report_power
report_utilization
report_timing_summary
```

Use the correct local path to the SAIF file and reopen a clean routed checkpoint between workload analyses.

## 15. Limitations

- Power values are Vivado estimates, not physical hardware measurements.
- SAIF annotation coverage is partial, approximately 20–25%, with medium estimation confidence.
- Switching reduction is calculated across selected RTL core signals, not every physical FPGA net.
- The reported power values are rounded to milliwatt precision.
- FPGA I/O and static power contribute significantly to total on-chip power.
- Timing constraints assume an illustrative synchronous external interface.
- Functional agreement is demonstrated for the tested workloads rather than exhaustive formal equivalence.

## 16. Conclusion

The project demonstrates that operand isolation can effectively suppress unnecessary ALU switching during idle operation while preserving functional behavior.

The optimized architecture achieves approximately 89.5% reduction in selected core switching activity and up to 7.1% estimated dynamic power reduction under a mostly idle workload, while meeting the 80 MHz timing requirement.

The results highlight the trade-off between power optimization and additional hardware utilization.

## 17. Tools and Technologies

Verilog HDL | Xilinx Vivado | Artix-7 FPGA | RTL Simulation | SAIF | Synthesis | Placement and Routing | Static Timing Analysis | PPA Analysis
