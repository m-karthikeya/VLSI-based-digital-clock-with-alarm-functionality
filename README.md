# VLSI-Based Digital Clock with Alarm Functionality

## Project Overview

This project is a Front-End VLSI RTL Design and Verification implementation of a 24-hour digital clock with integrated alarm logic. The project focuses on rigorous synchronous sequential logic design, clock domain management, and behavioral verification using Verilog HDL.

## Tech Stack

* **Hardware Description Language:** Verilog HDL
* **Simulation & Compilation Engine:** Icarus Verilog (iverilog)
* **Waveform Verification:** GTKWave
* **Development Environment:** Visual Studio Code

## System Architecture

The system is logically partitioned into three core hardware modules:

1. **Clock Divider:** A parameterized sequential block that scales a high-frequency system clock down to a 1Hz enable pulse.
2. **Cascaded Time Counters:** * **Seconds Counter:** Modulo-60 synchronous counter.
* **Minutes Counter:** Modulo-60 synchronous counter, enabled by the seconds rollover.
* **Hours Counter:** Modulo-24 synchronous counter, enabled by the minutes rollover.
3. **Alarm Comparator:** A combinational logic block that continuously performs parallel evaluations of the current hour and minute registers against user-defined static alarm inputs, driving an output flag high upon a match.

## VLSI Design Methodology

Rather than relying on black-box synthesis tools, this project emphasizes Front-End Verification. The RTL code is strictly written to be hardware-synthesizable, adhering to standard VLSI design constraints:

* **Synchronous Resets:** Ensuring stable initialization without metastability across all system flip-flops.
* **Non-Blocking Assignments:** Preventing logic race conditions and accurately modeling hardware flip-flop generation.
* **Cascaded Clock Enables:** Utilizing a single global clock domain and relying on the 1Hz pulse as a logic enable, avoiding the asynchronous clock-skew issues common in multi-clock FPGA designs.

## Repository Structure

```text
VLSI-based-digital-clock-with-alarm-functionality/
|-- .gitignore
|-- README.md
|-- hardware_logic/
|   `-- digital_clock_top.v
|-- images/
|   |-- simulation_dashboard_log.png
|   `-- waveform_alarm_trigger.png
|-- simulation/
|   `-- .gitkeep
|-- testbenches/
|   `-- tb_digital_clock.v
`-- waveforms/
    `-- .gitkeep

```





## How to Run the Simulation

**1. Clone the repository:**

```bash
git clone https://github.com/m-karthikeya/VLSI-based-digital-clock-with-alarm-functionality.git
cd VLSI-based-digital-clock-with-alarm-functionality

```

**2. Compile the Verilog RTL and Testbench:**

```bash
iverilog -o simulation/clock_sim.vvp hardware_logic/digital_clock_top.v testbenches/tb_digital_clock.v

```

**3. Execute the simulation:**

```bash
vvp simulation/clock_sim.vvp

```

**4. View the Waveforms:**

```bash
gtkwave waveforms/clock_sim.vcd

```

## Visual Showcase

### Terminal UI Dashboard Simulation
The Verilog testbench includes an automated ASCII UI that filters the clock ticks and renders system status exactly at critical state changes (system boot, one second before alarm, and the precise alarm trigger point).

![Simulation Dashboard Log](images/simulation_dashboard_log.png)

### GTKWave Verification Output
The waveform dump verifies the exact moment the combinational comparator asserts the trigger. Signals are logically grouped by Clock, Counters, User Inputs, and Outputs to prove temporal accuracy.

![Waveform Alarm Trigger](images/waveform_alarm_trigger.png)

## Future Scope
* **Hardware Implementation:** Synthesize the RTL design onto a physical FPGA board (such as the Xilinx Basys 3), mapping the clock and alarm inputs to physical switches and the outputs to a 7-segment display and LEDs.
* **12-Hour Format Toggle:** Implement a parameter or physical switch to seamlessly toggle the clock logic between 24-hour and 12-hour AM/PM formats.
* **Debounce Logic:** Integrate switch debouncing modules for physical hardware buttons to allow users to manually set the current time and alarm registers without multi-triggering.
* **Snooze Functionality:** Add an interactive snooze state machine that temporarily pauses the alarm trigger for a set duration (e.g., 5 minutes) before re-evaluating the comparator.