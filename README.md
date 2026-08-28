# PWM IP Core

![Verilog](https://img.shields.io/badge/Verilog-HDL-blue)
![Coverage](https://img.shields.io/badge/Code_Coverage-99.4%25-brightgreen)
![Tests](https://img.shields.io/badge/Tests-22_Passing-success)
![Tool](https://img.shields.io/badge/Tool-QuestaSim-orange)

> A configurable 8-bit PWM timer IP core with APB bus interface, full verification environment, and **99.4% code coverage**.

A configurable **Pulse-Width Modulation (PWM) timer IP core** implemented in Verilog HDL. The design provides an APB-style register interface, programmable timer period and duty cycle, selectable timer clock division, status flags, and interrupt outputs. The repository also includes a directed Verilog verification environment, regression tests, and code-coverage results.

## Features

- 8-bit programmable timer/counter
- APB-style read/write register interface
- Four selectable timer clock inputs: `PCLK/2`, `PCLK/4`, `PCLK/8`, and `PCLK/16` in the provided testbench
- Programmable timer period through `TDRA`
- Programmable PWM duty cycle through `TDRB`
- Timer enable/disable control
- PWM mode enable/disable control
- Overflow and compare-match status flags
- Independent overflow and compare-B interrupt enables
- Directed regression test suite
- Questa/ModelSim code-coverage flow

## Architecture

![Block Diagram](docs/images/block_diagram.svg)

## Register Map

| Address | Register | Width | Reset | Access | Description |
|---|---|---:|---:|---|---|
| `3'b000` | `TCR` | 8-bit | `0x00` | R/W | Timer and PWM control |
| `3'b001` | `TDRA` | 8-bit | `0xFF` | R/W | Timer period / top value |
| `3'b010` | `TDRB` | 8-bit | `0x00` | R/W | PWM compare-B / duty value |
| `3'b011` | `TSR` | 2-bit | `0x0` | R / W1C | Timer status flags |
| `3'b100` | `TIER` | 2-bit | `0x0` | R/W | Interrupt enable register |

`TCNT` is an internal 8-bit counter and is not directly mapped to the bus interface.

### TCR — Timer Control Register

| Bit | Name | Description |
|---:|---|---|
| 7 | `PWM_EN` | `1`: enable PWM mode, `0`: force `pwm_out` low |
| 4 | `TIMER_EN` | `1`: enable timer counting, `0`: hold `TCNT` and force `pwm_out` low |
| 1:0 | `CLK_SEL` | Select one of the four `clk_counter` inputs |

Clock selection used by the provided testbench:

| `TCR[1:0]` | Selected input | Effective testbench clock |
|---|---|---|
| `00` | `clk_counter[0]` | `PCLK/2` |
| `01` | `clk_counter[1]` | `PCLK/4` |
| `10` | `clk_counter[2]` | `PCLK/8` |
| `11` | `clk_counter[3]` | `PCLK/16` |

### TSR — Timer Status Register

| Bit | Name | Hardware behavior | Software behavior |
|---:|---|---|---|
| 0 | `OVF` | Set when `TCNT == TDRA` on a timer tick | Write `1` to clear |
| 1 | `CMPB` | Set when `TCNT == TDRB` on a timer tick | Write `1` to clear |

Hardware has priority when setting the status flags.

### TIER — Timer Interrupt Enable Register

| Bit | Name | Description |
|---:|---|---|
| 0 | `OVF_IE` | Enables `irq_ovf` when `TSR[0]` is set |
| 1 | `CMPB_IE` | Enables `irq_cmpb` when `TSR[1]` is set |

The interrupt outputs are generated as:

```text
irq_ovf  = TSR[0] & TIER[0]
irq_cmpb = TSR[1] & TIER[1]
```

## Timer Operation

When `TCR[4]` is set, `TCNT` increments on a detected rising edge of the selected timer clock. The counter runs from `0` to `TDRA` and then returns to `0`.

```text
0 -> 1 -> 2 -> ... -> TDRA -> 0 -> ...
```

Therefore, one timer period contains approximately `TDRA + 1` timer ticks.

## PWM Operation

PWM output is active only when both the timer and PWM mode are enabled:

```text
TCR[4] = 1   // timer enable
TCR[7] = 1   // PWM enable
```

For a normal setting where `0 < TDRB < TDRA`, the output is driven high at the beginning of the timer period and low when `TCNT` reaches `TDRB`.

Approximate duty cycle:

```text
Duty cycle = TDRB / (TDRA + 1)
```

Boundary cases are explicitly handled by the RTL:

- `TDRB = 0` -> 0% duty cycle
- `TDRB = TDRA` -> 100% duty cycle
- Timer disabled -> `pwm_out = 0`
- PWM mode disabled -> `pwm_out = 0`

## Verification Environment

The testbench is written in Verilog and consists of:

- `testbench/testbench_pwm_ip_core.v` — top-level verification environment
- `vip/cpu.v` — APB-style bus master tasks (`MOVT` for write and `MOVF` for read)
- `testcases/` — directed testcase library
- `sim/makefile` — compile, simulation, regression, and coverage automation

During RTL simulation, `PREADY` is randomized to exercise APB wait-state behavior. Under `SYNTHESIS`, `PREADY` is tied high.

## Regression Tests

The regression currently contains 22 directed tests covering:

| Area | Testcases |
|---|---|
| Register access | `TCR_write_read`, `TDRA_write_read`, `TDRB_write_read` |
| Counter | `count_up`, `counter_reset_TDRA`, `counter_pause` |
| PWM | `pwm`, `pwm_duty_0`, `pwm_duty_100`, `pwm_mode_disabled`, `pwm_timer_disabled` |
| Interrupts / flags | `irq_ovf_enabled`, `irq_cmpb_enabled`, `ovf_flag_no_irq`, `cmpb_flag_no_irq` |
| Clock selection | `clk_div_2`, `clk_div_4`, `clk_div_8`, `clk_div_16` |
| Boundary cases | `boundary_tdra_0`, `boundary_tdra_1` |
| Coverage closure | `test_coverage_holes` |

The included regression report shows all 22 tests passing.

## Coverage Results

The included Questa/ModelSim coverage report for `rtl/pwm_ip_core.v` reports:

| Metric | Coverage |
|---|---:|
| Statements | 100.0% |
| Branches | 100.0% |
| FEC condition terms | 100.0% |
| FEC expression terms | 100.0% |
| Toggle bins | 97.4% |
| Total code coverage | **99.4%** |

Reports are available in:

```text
sim/coverage/sumary_rp.txt
sim/coverage/details_rp.txt
sim/regress_report.list
```

## Project Structure

> **Note:** The `docs/images/` directory contains architectural diagrams used in this README.

```text
PWM-IP-Core/
├── rtl/
│   └── pwm_ip_core.v
├── testbench/
│   └── testbench_pwm_ip_core.v
├── vip/
│   └── cpu.v
├── testcases/
│   ├── TCR_write_read.v
│   ├── TDRA_write_read.v
│   ├── TDRB_write_read.v
│   ├── ...
│   └── test_coverage_holes.v
├── sim/
│   ├── makefile
│   ├── compile.f
│   ├── rtl.f
│   ├── tb.f
│   ├── test.list
│   ├── regress_report.list
│   └── coverage/
│       ├── sumary_rp.txt
│       └── details_rp.txt
├── docs/
│   └── images/
│       └── block_diagram.svg
├── .gitignore
└── README.md
```

Generated simulation databases, waveform files, logs, work libraries, and HTML coverage output are intentionally excluded from version control.

## Running the Simulation

### Requirements

- QuestaSim or ModelSim
- GNU Make
- A shell environment that supports the commands used by the provided `makefile`

Run commands from the `sim/` directory.

### Run one testcase

```bash
cd sim
make TEST_NAME=pwm
```

Other examples:

```bash
make TEST_NAME=TCR_write_read
make TEST_NAME=clk_div_8
make TEST_NAME=irq_ovf_enabled
```

The Makefile copies the selected testcase to the generated file `testcases/test_case.v` before compilation. This file is intentionally ignored by Git.

### Run the complete functional regression

```bash
make regress_core
```

### Run the coverage regression

```bash
make regress_cov
```

The coverage flow generates UCDB databases, merges them, and produces summary/detail reports.

## Tools and Languages

- Verilog HDL
- QuestaSim / ModelSim
- GNU Make
- Git / GitHub

## Skills Demonstrated

- **RTL Design** — Synthesizable Verilog HDL with clean coding practices
- **Bus Protocol** — APB-style register interface implementation
- **Verification** — Directed testbench with 22 regression tests
- **Coverage Analysis** — Statement, branch, condition, expression, and toggle coverage (99.4%)
- **Automation** — Makefile-driven compile, simulate, regress, and coverage flow

## Notes

This project was developed as a **graduation thesis (đồ án tốt nghiệp)** focusing on RTL design and verification for a programmable PWM/timer peripheral. The repository demonstrates clean RTL organization, register-based control, directed verification methodology, regression testing, and code-coverage analysis.
