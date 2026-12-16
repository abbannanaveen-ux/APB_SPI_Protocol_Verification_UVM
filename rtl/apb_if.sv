interface apb_if(input bit clk);

	bit pclk;
	logic presetn;
	logic psel;
	logic pwrite;
	logic penable;
	logic pready;
	logic pslverr;
	logic [2:0] paddr;
	logic [7:0] pwdata,prdata;
	
	assign pclk = clk;
	
	clocking apb_drv_cb@(posedge pclk);
		default input #1 output #1;
		
		output psel;
		output presetn;
		output pwrite;
		output pwdata;
		output paddr;
		output penable;
		input prdata;
		input pready;
		input pslverr;
		
	endclocking
	
	clocking apb_mon_cb@(posedge pclk);
		default input #1 output #1;
	
		input psel;
		input presetn;
		input pwrite;
		input pwdata;
		input paddr;
		input penable;
		input prdata;
		input pready;
		input pslverr;
		
	endclocking
	
	modport APB_DRV_MP(clocking apb_drv_cb);
	modport APB_MON_MP(clocking apb_mon_cb);
	
endinterface
	
	