# Makefile for APB-SPI UVM Testbench

# SIMULATOR = Questa for Mentor's QuestaSim
# SIMULATOR = VCS for Synopsys's VCS

SIMULATOR = VCS

FSDB_PATH = /home/cad/eda/SYNOPSYS/verdi_vX-2025.06/verdi/X-2025.06/share/PLI/VCS/LINUX64

RTL = ../rtl/*
work = work # library name
SVTB1 = ../tb/top.sv
INC = +incdir+../tb +incdir+../test +incdir+../APB_agent +incdir+../SPI_agent
SVTB2 = ../test/test_pkg.sv

VSIMOPT = -vopt -voptargs=+acc
VSIMCOV = -coverage -sva
VSIMBATCH1 = -c -do "log -r /*; coverage save -onexit spi_cov1; run -all; exit"
VSIMBATCH2 = -c -do "log -r /*; coverage save -onexit spi_cov2; run -all; exit"
VSIMBATCH3 = -c -do "log -r /*; coverage save -onexit spi_cov3; run -all; exit"
VSIMBATCH4 = -c -do "log -r /*; coverage save -onexit spi_cov4; run -all; exit"

help:
	@echo =============================================================================================================
	@echo "! USAGE      --  make target                                                                               !"
	@echo "! clean      =>  Clean earlier logs, waveforms, coverage, and intermediate files.                         !"
	@echo "! sv_cmp     =>  Create library and compile RTL and UVM testbench code.                                  !"
	@echo "! run_test   =>  Clean, compile, and run cpol0_cpha0_test in batch mode.                                 !"
	@echo "! run_test1  =>  Run cpol0_cpha1_test in batch mode.                                                     !"
	@echo "! run_test2  =>  Run cpol1_cpha0_test in batch mode.                                                     !"
	@echo "! run_test3  =>  Run cpol1_cpha1_test in batch mode.                                                     !"
	@echo "! view_wave1 =>  View waveform for cpol0_cpha0_test (wave1.fsdb / wave_file1.wlf).                      !"
	@echo "! view_wave2 =>  View waveform for cpol0_cpha1_test (wave2.fsdb / wave_file2.wlf).                      !"
	@echo "! view_wave3 =>  View waveform for cpol1_cpha0_test (wave3.fsdb / wave_file3.wlf).                      !"
	@echo "! view_wave4 =>  View waveform for cpol1_cpha1_test (wave4.fsdb / wave_file4.wlf).                      !"
	@echo "! regress    =>  Clean, compile, and run all 4 SPI clock-mode tests in batch mode.                       !"
	@echo "! report     =>  Merge coverage databases across all 4 testcases and generate report.                      !"
	@echo "! cov        =>  Open merged coverage report.                                                             !"
	@echo =============================================================================================================

clean : clean_$(SIMULATOR)
sv_cmp : sv_cmp_$(SIMULATOR)
run_test : run_test_$(SIMULATOR)
run_test1 : run_test1_$(SIMULATOR)
run_test2 : run_test2_$(SIMULATOR)
run_test3 : run_test3_$(SIMULATOR)
view_wave1 : view_wave1_$(SIMULATOR)
view_wave2 : view_wave2_$(SIMULATOR)
view_wave3 : view_wave3_$(SIMULATOR)
view_wave4 : view_wave4_$(SIMULATOR)
regress : regress_$(SIMULATOR)
report : report_$(SIMULATOR)
cov : cov_$(SIMULATOR)

# ----------------------------- Start of Definitions for Mentor's Questa Specific Targets -------------------------------#

sv_cmp_Questa:
	vlib $(work)
	vmap work $(work)
	vlog -work $(work) $(RTL) $(INC) $(SVTB2) $(SVTB1)

run_test_Questa: sv_cmp
	vsim -cvgperinstance $(VSIMOPT) $(VSIMCOV) $(VSIMBATCH1) -wlf wave_file1.wlf -l test1.log -sv_seed random work.top +UVM_TESTNAME=cpol0_cpha0_test
	vcover report -cvg -details -nocompactcrossbins -codeAll -assert -directive -html spi_cov1

run_test1_Questa:
	vsim -cvgperinstance $(VSIMOPT) $(VSIMCOV) $(VSIMBATCH2) -wlf wave_file2.wlf -l test2.log -sv_seed random work.top +UVM_TESTNAME=cpol0_cpha1_test
	vcover report -cvg -details -nocompactcrossbins -codeAll -assert -directive -html spi_cov2

run_test2_Questa:
	vsim -cvgperinstance $(VSIMOPT) $(VSIMCOV) $(VSIMBATCH3) -wlf wave_file3.wlf -l test3.log -sv_seed random work.top +UVM_TESTNAME=cpol1_cpha0_test
	vcover report -cvg -details -nocompactcrossbins -codeAll -assert -directive -html spi_cov3

run_test3_Questa:
	vsim -cvgperinstance $(VSIMOPT) $(VSIMCOV) $(VSIMBATCH4) -wlf wave_file4.wlf -l test4.log -sv_seed random work.top +UVM_TESTNAME=cpol1_cpha1_test
	vcover report -cvg -details -nocompactcrossbins -codeAll -assert -directive -html spi_cov4

view_wave1_Questa:
	vsim -view wave_file1.wlf

view_wave2_Questa:
	vsim -view wave_file2.wlf

view_wave3_Questa:
	vsim -view wave_file3.wlf

view_wave4_Questa:
	vsim -view wave_file4.wlf

report_Questa:
	vcover merge spi_cov spi_cov1 spi_cov2 spi_cov3 spi_cov4
	vcover report -cvg -details -nocompactcrossbins -codeAll -assert -directive -html spi_cov

regress_Questa: clean_Questa run_test_Questa run_test1_Questa run_test2_Questa run_test3_Questa report_Questa cov_Questa

cov_Questa:
	firefox covhtmlreport/index.html&

clean_Questa:
	rm -rf transcript* *log* fcover* covhtml* spi_cov* *.wlf modelsim.ini work
	clear

# ----------------------------- End of Definitions for Mentor's Questa Specific Targets -------------------------------#

# ----------------------------- Start of Definitions for Synopsys's VCS Specific Targets -------------------------------#

sv_cmp_VCS:
	vcs -l vcs.log -timescale=1ns/1ps -sverilog -ntb_opts uvm -debug_access+all -full64 -kdb -lca -P $(FSDB_PATH)/novas.tab $(FSDB_PATH)/pli.a $(RTL) $(INC) $(SVTB2) $(SVTB1)

run_test_VCS: clean sv_cmp_VCS
	./simv -a vcs.log +fsdbfile+wave1.fsdb -cm_dir ./spi_cov1 +ntb_random_seed_automatic +UVM_TESTNAME=cpol0_cpha0_test
	urg -dir spi_cov1.vdb -format both -report urgReport1

run_test1_VCS:
	./simv -a vcs.log +fsdbfile+wave2.fsdb -cm_dir ./spi_cov2 +ntb_random_seed_automatic +UVM_TESTNAME=cpol0_cpha1_test
	urg -dir spi_cov2.vdb -format both -report urgReport2

run_test2_VCS:
	./simv -a vcs.log +fsdbfile+wave3.fsdb -cm_dir ./spi_cov3 +ntb_random_seed_automatic +UVM_TESTNAME=cpol1_cpha0_test
	urg -dir spi_cov3.vdb -format both -report urgReport3

run_test3_VCS:
	./simv -a vcs.log +fsdbfile+wave4.fsdb -cm_dir ./spi_cov4 +ntb_random_seed_automatic +UVM_TESTNAME=cpol1_cpha1_test
	urg -dir spi_cov4.vdb -format both -report urgReport4

view_wave1_VCS:
	verdi -ssf wave1.fsdb

view_wave2_VCS:
	verdi -ssf wave2.fsdb

view_wave3_VCS:
	verdi -ssf wave3.fsdb

view_wave4_VCS:
	verdi -ssf wave4.fsdb

report_VCS:
	urg -dir spi_cov1.vdb spi_cov2.vdb spi_cov3.vdb spi_cov4.vdb -dbname merged_dir/merged_test -format both -report urgReport

regress_VCS: clean_VCS sv_cmp_VCS run_test_VCS run_test1_VCS run_test2_VCS run_test3_VCS report_VCS

cov_VCS:
	verdi -cov -covdir merged_dir.vdb

clean_VCS:
	rm -rf simv* csrc* *.tmp *.vpd *.vdb *.key *.log *hdrs.h urgReport* *.fsdb novas* verdi* spi_cov*
	clear

# ----------------------------- END of Definitions for Synopsys's VCS Specific Targets -------------------------------#
