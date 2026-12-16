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
