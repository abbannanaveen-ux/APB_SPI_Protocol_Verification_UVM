class apb_driver extends uvm_driver #(apb_trans);

	`uvm_component_utils(apb_driver);
	
	virtual apb_if.APB_DRV_MP vif;
	
	apb_agent_config apb_cfg;

	extern function new(string name = "apb_driver",uvm_component parent );
	extern function void build_phase(uvm_phase phase);
	extern function void connect_phase(uvm_phase phase);
	extern task run_phase(uvm_phase phase);
	extern task drive_to_dut(apb_trans trans);
	

endclass

	function apb_driver::new(string name = "apb_driver",uvm_component parent);
		super.new(name,parent);
	endfunction
	
	function void apb_driver::build_phase(uvm_phase phase);
		super.build_phase(phase);
			if(!uvm_config_db #(apb_agent_config)::get(this,"","apb_agent_config",apb_cfg))
				`uvm_fatal("apb_cfg","cant get apb_cfg from uvm cfg db ")
	endfunction	
	
	function void apb_driver::connect_phase(uvm_phase phase);
		super.connect_phase(phase);
		vif = apb_cfg.vif;
	endfunction
	
	task apb_driver::run_phase(uvm_phase phase);
		@(vif.apb_drv_cb);
		vif.apb_drv_cb.presetn <= 0;
		@(vif.apb_drv_cb);
		vif.apb_drv_cb.presetn <= 1;
		forever
			begin
				seq_item_port.get_next_item(req);
				drive_to_dut(req);
				seq_item_port.item_done();
			end
	endtask
	
	task apb_driver::drive_to_dut(apb_trans trans);
		//setup phase
		@(vif.apb_drv_cb);
		vif.apb_drv_cb.presetn <= 1'b1;
		vif.apb_drv_cb.psel <= 1'b1;
		vif.apb_drv_cb.penable <= 1'b0;
		vif.apb_drv_cb.paddr <= trans.paddr;
		vif.apb_drv_cb.pwrite <= trans.pwrite;
		
		//check for pwrite,if true then send Pdata
		//else recieve the prdata in next cycle
		if(trans.pwrite)
		vif.apb_drv_cb.pwdata <= trans.pwdata;
		
		//wait for next cycle & make penable as high
		//access phase
		@(vif.apb_drv_cb);
		vif.apb_drv_cb.psel <= 1'b1;
		vif.apb_drv_cb.penable <= 1'b1;
		wait(vif.apb_drv_cb.pready)
		
		if(trans.pwrite == 1'b0)
			trans.prdata <= vif.apb_drv_cb.prdata;
			`uvm_info(get_type_name(),$sformatf("this transaction send to the dut \n %s",trans.sprint),UVM_LOW)
			
		apb_cfg.apb_drv_sent_xtn_cnt++;
		
		//Idle phase
		vif.apb_drv_cb.psel <= 1'b0;
		vif.apb_drv_cb.penable <= 1'b0;
		  
	endtask
		
		

	
