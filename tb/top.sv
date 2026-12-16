module top;

	import test_pkg::*;
	import uvm_pkg::*;

	`include "uvm_macros.svh"

	bit clock;
	always
		#10 clock =! clock;
		
	apb_if in0(clock);
	spi_if in1(clock);
	
	apb_spi dut (.pclk(in0.pclk),
			.preset_n(in0.presetn),
			.paddr_i(in0.paddr),
			.pwrite_i(in0.pwrite),
			.psel_i(in0.psel),
			.penable_i(in0.penable),
			.pwdata_i(in0.pwdata),
			.prdata_o(in0.prdata),
			.pready_o(in0.pready),
			.pslverr_o(in0.pslverr),
			
			.ss_o(in1.ss),
			.sclk_o(in1.sclk),
			.spi_interrupt_req_o(in1.spi_interrupt_req),
			.mosi_o(in1.mosi),
			.miso_i(in1.miso));
	
	initial
		begin
			uvm_config_db #(virtual apb_if)::set(null,"*","apb_if",in0);
			
			uvm_config_db #(virtual spi_if)::set(null,"*","spi_if",in1);
			
			run_test;
		end
endmodule