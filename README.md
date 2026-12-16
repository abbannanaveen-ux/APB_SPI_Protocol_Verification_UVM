# APB-Based SPI Protocol Verification (UVM)

SystemVerilog and UVM testbench for verifying an APB-to-SPI protocol bridge across all four SPI clock modes (`CPOL` and `CPHA` combinations), featuring modular APB and SPI agents, a self-checking scoreboard, and VCS/Questa simulation support.
SystemVerilog &amp;

---

## 📌 Overview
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
|  |  |  +------------------+  |         |  |  +------------------+  |  |  |
|  |  |  |  APB Sequencer   |  |         |  |  |  SPI Sequencer   |  |  |  |
|  |  |  +--------+---------+  |         |  |  +--------+---------+  |  |  |
|  |  |           |            |         |  |           |            |  |  |
|  |  |  +--------v---------+  |         |  |  +--------v---------+  |  |  |
|  |  |  |    APB Driver    |  |         |  |  |    SPI Driver    |  |  |  |
|  |  |  +--------+---------+  |         |  |  +--------+---------+  |  |  |
|  |  |           |            |         |  |           |            |  |  |
|  |  |  +--------v---------+  |         |  |  +--------v---------+  |  |  |
|  |  |  |   APB Monitor    |  |         |  |  |   SPI Monitor    |  |  |  |
|  |  |  +--------+---------+  |         |  |  +--------+---------+  |  |  |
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

## 📁 Directory Structure

APB-SPI-Protocol-Verification-UVM/
├── rtl/                  # DUT RTL source files (APB-SPI bridge)
├── APB_agent/            # APB transaction, sequencer, driver, monitor, agent
├── SPI_agent/            # SPI transaction, sequencer, driver, monitor, agent
├── tb/                   # Environment, scoreboard, interfaces, and top.sv
├── test/                 # test_pkg.sv and UVM test classes
├── sim/                  # Makefile and simulation run targets
├── docs/                 # Diagrams, waveform notes, and verification docs
├── .gitignore
└── README.md

## ⏱️ Clock Polarity & Phase (CPOL / CPHA) Convention
CPOL (Clock Polarity): Sets the idle state of SCLK (0 = low, 1 = high).

CPHA (Clock Phase): Controls sampling and shifting timing within each clock cycle:

CPHA = 0: Sample on the leading (first) clock edge after active chip-select; shift/update on the trailing (second) edge.

CPHA = 1: Shift/update on the leading (first) clock edge after active chip-select; sample on the trailing (second) edge.

```markdown
## ✅ Verification Test Plan

Test ID,Make Target,UVM Test Name (+UVM_TESTNAME),"SPI Mode (CPOL, CPHA)",Stimulus & Scenario,Expected Behavior & Checking,Artifacts
TC_01,run_test,cpol0_cpha0_test,"Mode 0 (CPOL=0, CPHA=0)",Configure SPI mode 0 via APB and run transfers,SCLK idles low; samples on leading edge and shifts on trailing edge; scoreboard matches,"wave1.fsdb, spi_cov1.vdb"
TC_02,run_test1,cpol0_cpha1_test,"Mode 1 (CPOL=0, CPHA=1)",Configure SPI mode 1 via APB and run transfers,SCLK idles low; shifts on leading edge and samples on trailing edge; scoreboard matches,"wave2.fsdb, spi_cov2.vdb"
TC_03,run_test2,cpol1_cpha0_test,"Mode 2 (CPOL=1, CPHA=0)",Configure SPI mode 2 via APB and run transfers,SCLK idles high; samples on leading edge and shifts on trailing edge; scoreboard matches,"wave3.fsdb, spi_cov3.vdb"
TC_04,run_test3,cpol1_cpha1_test,"Mode 3 (CPOL=1, CPHA=1)",Configure SPI mode 3 via APB and run transfers,SCLK idles high; shifts on leading edge and samples on trailing edge; scoreboard matches,"wave4.fsdb, spi_cov4.vdb"

## 🚀 How Regression Ties Together & How to Run

Running make regress automates the full verification flow:

Clean & Compile (clean_VCS → sv_cmp_VCS): Cleans old logs/coverage/waveforms and compiles RTL, test_pkg.sv, and top.sv into simv with UVM and FSDB/coverage enabled.

Execute All 4 Tests (run_test–run_test3): Runs cpol0_cpha0_test, cpol0_cpha1_test, cpol1_cpha0_test, and cpol1_cpha1_test, producing wave1.fsdb–wave4.fsdb and spi_cov1.vdb–spi_cov4.vdb.

Merge Coverage (report_VCS): Runs urg to merge all four .vdb coverage databases into merged_dir/merged_test.

## 🐛 Key Bugs Debugged

Bug,Root Cause,Fix
Duplicate APB monitor prints,Level-sensitive wait collected the same transfer again while APB signals were still asserted,Sample on clocking-block events and collect only when PSEL && PENABLE && PREADY
Incorrect scoreboard matches,Latest APB and SPI transactions could belong to different transfers,Queue transactions and compare corresponding APB and SPI transfers
Scoreboard mismatches did not fail tests,Mismatches were logged with uvm_info,Report mismatches with uvm_error
MOSI byte mismatch,"DUT MOSI is serial (1 bit), but the testbench compared it as an 8-bit value",Assemble eight sampled MOSI bits before comparing with APB write data
SPI shift counter wraparound,Three-bit counters cannot represent the terminal count of eight; unsigned count >= 0 checks are always true,Widen counters and stop shifting after eight bits
Incorrect APB read sampling,Driver sampled PRDATA without synchronizing to a clocking-block event,"Wait for PREADY on the APB clocking block, then sample PRDATA"
Missing MISO stimulus,Some tests created miso_seq but did not start it,Start the MISO sequence in tests that require SPI response data

Common Commands (from sim/)

make regress      # Clean, compile, run all 4 mode tests, and merge coverage
make run_test     # Run cpol0_cpha0_test only
make view_wave1   # Open wave1.fsdb in Verdi
make cov          # Open merged coverage report in Verdi
make clean        # Remove generated simulation, waveform, and coverage files

🗺️ Roadmap / Future Enhancements (v2.0)

[ ] Integrate UVM Register Abstraction Layer (RAL) for register modeling and built-in register tests.

[ ] Add a Virtual Sequencer to coordinate APB and SPI sequences across interfaces.

[ ] Add reset, error/boundary (PSLVERR), and multi-frame stress scenarios.

[ ] Add SystemVerilog Assertions (SVA) and Functional Coverage bins once core tests are expanded.
