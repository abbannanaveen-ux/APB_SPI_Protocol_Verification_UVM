class apb_trans extends uvm_sequence_item;

	`uvm_object_utils(apb_trans)
	
	rand bit presetn;
	rand bit pwrite;
	bit psel;
	bit penable;
	rand bit [2:0]paddr;
	rand bit [7:0]pwdata;
	bit [7:0]prdata;
	bit pready;
	bit pslverr;
	
	constraint valid_address{if(!pwrite)
					paddr inside {[0:3],5};
				else
					paddr inside {[0:2],5};}

	extern function new(string name = "apb_trans");
	extern function void do_print(uvm_printer printer);
	
endclass
	
	function apb_trans::new(string name = "apb_trans");
		super.new(name);
	endfunction
	
	function void apb_trans::do_print(uvm_printer printer);
		super.do_print(printer);
		
		printer.print_field("presetn",this.presetn,1,UVM_BIN);
		printer.print_field("pwrite",this.pwrite,1,UVM_BIN);
		printer.print_field("psel",this.psel,1,UVM_BIN);
		printer.print_field("penable",this.penable,1,UVM_BIN);
		printer.print_field("paddr",this.paddr,3,UVM_BIN);
		printer.print_field("pwdata",this.pwdata,8,UVM_BIN);
		printer.print_field("prdata",this.prdata,8,UVM_BIN);
		printer.print_field("pready",this.pready,1,UVM_BIN);
		printer.print_field("pslverr",this.pslverr,1,UVM_BIN);
	
	endfunction
	
	
	
	
	
	
	

	
	