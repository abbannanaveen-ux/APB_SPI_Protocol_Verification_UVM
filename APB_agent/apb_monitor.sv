class apb_monitor extends uvm_monitor;

	`uvm_component_utils(apb_monitor)
	
	virtual apb_if.APB_MON_MP vif;
	
	uvm_analysis_port#(apb_trans) apb_port;
	
	apb_agent_config apb_cfg;

	extern function new(string name = "apb_monitor",uvm_component parent);
	extern function void build_phase(uvm_phase phase);
	extern function void connect_phase(uvm_phase phase);
	extern task run_phase(uvm_phase phase);
	extern task collect_data;
	

endclass

	function apb_monitor::new(string name = "apb_monitor",uvm_component parent);
		super.new(name,parent);
		apb_port = new("apb_port",this);
	endfunction
	
	function void apb_monitor::build_phase(uvm_phase phase);
		super.build_phase(phase);
		
		if(!uvm_config_db #(apb_agent_config)::get(this,"","apb_agent_config",apb_cfg))
				`uvm_fatal("apb_cfg","cant get apb_cfg from uvm cfg db ")
				
	endfunction
	
	function void apb_monitor::connect_phase(uvm_phase phase);
		super.connect_phase(phase);
		vif = apb_cfg.vif;
	endfunction
		
	task apb_monitor::run_phase(uvm_phase phase);
		forever
			begin
				collect_data;
			end
	endtask;
	
	task apb_monitor::collect_data;
		apb_trans trans;
		trans = apb_trans::type_id::create("trans");
	
		//wait for both penable & pready to become high
		//collect all the address & control information
		wait(vif.apb_mon_cb.penable && vif.apb_mon_cb.pready);
		trans.presetn = vif.apb_mon_cb.presetn;
		trans.psel = vif.apb_mon_cb.psel;
		trans.penable = vif.apb_mon_cb.penable;
		trans.paddr = vif.apb_mon_cb.paddr;
		trans.pwrite = vif.apb_mon_cb.pwrite;
		
		//check for pwrite,if it is high collect pwdata
		//else collect the prdata
		
		if(vif.apb_mon_cb.pwrite)
			trans.pwdata = vif.apb_mon_cb.pwdata;
		else
			begin
				trans.prdata = vif.apb_mon_cb.prdata;
				trans.pready = vif.apb_mon_cb.pready;
				trans.pslverr = vif.apb_mon_cb.pslverr;
			end
		
		`uvm_info(get_type_name(),$sformatf("the data collected from apb monitor is \n %s",trans.sprint),UVM_LOW)
		
		apb_port.write(trans);
		apb_cfg.apb_mon_rcvd_xtn_cnt++;
		
	endtask
		
		
		
	
	
	
	
	
