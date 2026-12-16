# APB-Based SPI Protocol Verification Using UVM

![SystemVerilog](https://img.shields.io/badge/SystemVerilog-UVM-blue)
![Simulator](https://img.shields.io/badge/Simulator-VCS%20%7C%20QuestaSim-green)
![Tests](https://img.shields.io/badge/Tests-4%20SPI%20Modes-informational)
![Status](https://img.shields.io/badge/Status-v1.0%20Completed-success)

A modular SystemVerilog and UVM testbench built to verify an APB-interfaced SPI protocol bridge across all four SPI clock modes (`CPOL` and `CPHA` combinations), featuring dedicated APB and SPI agents, a self-checking scoreboard, and `Makefile`-driven simulation/coverage targets.

---

## 📌 Project Overview
This repository implements a layered UVM verification environment to validate data transfers and control configuration across an **AMBA APB** slave interface and an **SPI** master/slave interface.

### Key Features (v1.0)
* **Modular UVM Architecture:** Dedicated APB and SPI agents (`APB_agent`, `SPI_agent`), sequences, environment, and scoreboard.
* **Self-Checking Scoreboard:** Compares expected APB transactions against observed SPI transfers to flag data mismatches.
* **Four SPI Clock Mode Tests:** Directed UVM tests covering `CPOL`/`CPHA` Modes 0, 1, 2, and 3 (`cpol0_cpha0_test` through `cpol1_cpha1_test`).
* **Regression & Coverage Flow:** Automated `Makefile` targets for single tests, full regression (`make regress`), FSDB waveforms (`wave1.fsdb`–`wave4.fsdb`), and `urg` coverage merging.
---

## 🏗️ Testbench Architecture

```text
+-----------------------------------------------------------------------+
|                               uvm_test                                |
|  +-----------------------------------------------------------------+  |
|  |                            uvm_env                              |  |
|  |  +------------------------+         +------------------------+  |  |
|  |  |       APB Agent        |         |       SPI Agent        |  |  |
|  |  |  +------------------+  |         |  +------------------+  |  |  |
|  |  |  |  APB Sequencer   |  |         |  |  SPI Sequencer   |  |  |  |
|  |  |  +--------+---------+  |         |  +--------+---------+  |  |  |
|  |  |           |            |         |           |            |  |  |
|  |  |  +--------v---------+  |         |  +--------v---------+  |  |  |
|  |  |  |    APB Driver    |  |         |  |    SPI Driver    |  |  |  |
|  |  |  +--------+---------+  |         |  +--------+---------+  |  |  |
|  |  |           |            |         |           |            |  |  |
|  |  |  +--------v---------+  |         |  +--------v---------+  |  |  |
|  |  |  |   APB Monitor    |  |         |  |   SPI Monitor    |  |  |  |
|  |  |  +--------+---------+  |         |  +--------+---------+  |  |  |
|  |  +-----------|------------+         +-----------|------------+  |  |
|  |              |          +------------+          |               |  |
|  |              +--------->| Scoreboard |<---------+               |  |
|  |                         +------------+                          |  |
|  +-----------------------------------------------------------------+  |
+-----------------------------------------------------------------------+
                  |                                  |
            [APB Interface]                    [SPI Interface]
                  |                                  |
                  v                                  v
         +---------------------------------------------------+
         |              DUT (APB-to-SPI Bridge)              |
         +---------------------------------------------------+
```

---

## 📁 Directory Structure

```text
APB-SPI-Protocol-Verification-UVM/
├── rtl/                  # DUT RTL source files (APB-SPI bridge)
├── APB_agent/            # APB transaction, sequencer, driver, monitor, agent
├── SPI_agent/            # SPI transaction, sequencer, driver, monitor, agent
├── tb/                   # Environment, scoreboard, interfaces, and top.sv
├── test/                 # test_pkg.sv and UVM test classes
├── sim/                  # Makefile and simulation run targets
├── docs/                 # Architecture diagrams, waveform notes, and docs
├── .gitignore
└── README.md
```

---

## 🔌 SPI Modes & Clock Edge Convention

* **`CPOL` (Clock Polarity):** Sets the idle state of `SCLK` (`0` = `LOW`, `1` = `HIGH`).
* **`CPHA` (Clock Phase):** Controls sampling and shifting timing within each clock cycle:
  * **`CPHA = 0`:** Sample on the **leading (first)** clock edge after active chip-select; shift/update on the **trailing (second)** edge.
  * **`CPHA = 1`:** Shift/update on the **leading (first)** clock edge after active chip-select; sample on the **trailing (second)** edge.

| Test ID | Make Target | UVM Test (`+UVM_TESTNAME`) | Mode | CPOL | CPHA | SCLK Idle | Edge Behavior | Artifacts |
|---------|-------------|----------------------------|------|------|------|-----------|---------------|-----------|
| `TC_01` | `run_test`  | `cpol0_cpha0_test`         |  0   |  0   |  0   | `LOW`     | Sample leading, shift trailing | `wave1.fsdb`, `spi_cov1.vdb` |
| `TC_02` | `run_test1` | `cpol0_cpha1_test`         |  1   |  0   |  1   | `LOW`     | Shift leading, sample trailing | `wave2.fsdb`, `spi_cov2.vdb` |
| `TC_03` | `run_test2` | `cpol1_cpha0_test`         |  2   |  1   |  0   | `HIGH`    | Sample leading, shift trailing | `wave3.fsdb`, `spi_cov3.vdb` |
| `TC_04` | `run_test3` | `cpol1_cpha1_test`         |  3   |  1   |  1   | `HIGH`    | Shift leading, sample trailing | `wave4.fsdb`, `spi_cov4.vdb` |

---

## 🐛 Key Bugs Debugged

|              Bug               |                           Root Cause                           |                               Fix                               |
|--------------------------------|----------------------------------------------------------------|-----------------------------------------------------------------|
| Duplicate APB monitor prints   | Level-sensitive wait re-captured while APB signals stayed high | Sample on clocking-block events when `PSEL && PENABLE && PREADY` |
| Incorrect scoreboard matches     | Latest APB and SPI items could belong to different transfers   | Queue transactions and compare matching APB/SPI transfers       |
| Scoreboard mismatches didn't fail | Mismatches were logged with `uvm_info`                       | Flag mismatches using `uvm_error`                             |
| MOSI byte mismatch             | Serial 1-bit `MOSI` was compared directly as an 8-bit value    | Assemble 8 sampled `MOSI` bits before comparing with APB data   |
| SPI shift counter wraparound   | 3-bit counter couldn't hold terminal count 8; unsigned `>= 0` always true | Widen counters and stop shifting after 8 bits                   |
| Incorrect APB read sampling    | Driver sampled `PRDATA` without clocking-block synchronization   | Wait for `PREADY` on APB clocking block before sampling `PRDATA` |
| Missing MISO stimulus          | Some tests created `miso_seq` without starting it              | Start `miso_seq` in tests requiring SPI response data           |

---

## 🚀 How Regression Ties Together & How to Run

Running `make regress` from `sim/` automates the full verification flow:

1. **Clean & Compile (`clean_VCS` → `sv_cmp_VCS`):** Removes prior logs, waveforms, and coverage dirs, then compiles RTL, `test_pkg.sv`, and `top.sv` into `simv` with UVM and FSDB/coverage enabled.
2. **Run All 4 Tests (`run_test`–`run_test3`):** Executes `cpol0_cpha0_test`, `cpol0_cpha1_test`, `cpol1_cpha0_test`, and `cpol1_cpha1_test`, generating `wave1.fsdb`–`wave4.fsdb` and `spi_cov1.vdb`–`spi_cov4.vdb`.
3. **Merge Coverage (`report_VCS`):** Uses `urg` to merge `spi_cov1.vdb`–`spi_cov4.vdb` into `merged_dir/merged_test`.

```bash
# 1. Clone the repository
git clone [https://github.com/abbannanaveen-ux/APB-SPI-Protocol-Verification-UVM.git](https://github.com/abbannanaveen-ux/APB-SPI-Protocol-Verification-UVM.git)
cd APB-SPI-Protocol-Verification-UVM/sim

# 2. Common Makefile commands
make regress      # Clean, compile, run all 4 mode tests, and merge coverage
make run_test     # Run cpol0_cpha0_test only
make view_wave1   # Open wave1.fsdb in Verdi
make cov          # Open merged coverage report in Verdi
make clean        # Remove generated simulation, waveform, and coverage files
```

---

## 🗺️ Roadmap / Future Enhancements (v2.0)

- [ ] Integrate **UVM Register Abstraction Layer (RAL)** for register modeling and automated register tests
- [ ] Add a **Virtual Sequencer** to coordinate APB and SPI sequences cleanly
- [ ] Add reset, boundary/error (`PSLVERR`), and multi-frame stress scenarios
- [ ] Add **SystemVerilog Assertions (SVA)** and **Functional Coverage** bins

---

## 🙋 Author

Naveen Abbanna
