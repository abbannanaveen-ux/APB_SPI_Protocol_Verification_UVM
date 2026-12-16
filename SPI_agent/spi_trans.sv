class spi_trans extends uvm_sequence_item;

	`uvm_object_utils(spi_trans)
	
	bit sclk;
	bit ss;
	bit [7:0] mosi;
	rand bit [7:0] miso;
	bit spi_interrupt_req;

	extern function new(string name = "spi_trans");
	extern function void do_print(uvm_printer printer);

endclass

	function spi_trans::new(string name = "spi_trans");
		super.new(name);
	endfunction
	
	function void spi_trans::do_print(uvm_printer printer);
		super.do_print(printer);
		
		printer.print_field("sclk",this.sclk,1,UVM_BIN);
		printer.print_field("ss",this.ss,1,UVM_BIN);
		printer.print_field("mosi",this.mosi,8,UVM_BIN);
		printer.print_field("miso",this.miso,8,UVM_BIN);
	endfunction