class spi_driver extends uvm_driver #(spi_trans);

	`uvm_component_utils(spi_driver);
	
	spi_agent_config spi_cfg;
	
	virtual spi_if.SPI_DRV_MP vif;
	
	bit cpol;
	bit cpha;
	bit lsb;
	bit [7:0] ctrl;

	extern function new(string name = "spi_driver",uvm_component parent);
	extern function void build_phase(uvm_phase phase);
	extern function void connect_phase(uvm_phase phase);
	extern task run_phase(uvm_phase phase);
	extern task drive_to_dut(spi_trans trans);

endclass

	function spi_driver::new(string name = "spi_driver",uvm_component parent);
		super.new(name,parent);
	endfunction

	function void spi_driver::build_phase(uvm_phase phase);
		super.build_phase(phase);
		
		if(!uvm_config_db #(spi_agent_config)::get(this,"","spi_agent_config",spi_cfg))
			`uvm_fatal("spi_cfg","cant get spi_cfg from uvm cfg db")
			
	endfunction
	
	function void spi_driver::connect_phase(uvm_phase phase);
		super.connect_phase(phase);
		vif = spi_cfg.vif;
	endfunction
	
	task spi_driver::run_phase(uvm_phase phase);
		super.run_phase(phase);
		forever
			begin
				seq_item_port.get_next_item(req);
				drive_to_dut(req);
				seq_item_port.item_done;
			end
	endtask
	
	task spi_driver::drive_to_dut(spi_trans trans);
		
		//get control register 
		if(!uvm_config_db #(bit[7:0])::get(this,"","bit[7:0]",ctrl))
			`uvm_fatal("ctrl","cant get ctrl from uvm cfg db")
			
			cpol = ctrl[3];
			cpha = ctrl[2];
			lsb = ctrl[0];
			
			//wait for slave select 
			wait(!vif.spi_drv_cb.ss);
			
			//cpha = 0--->drive first bit immediately
			if(!cpha)
				vif.spi_drv_cb.miso <= trans.miso[lsb ? 0:7];
				
			//drive 8 bits
			for (int i = (cpha?0:1);i<8;i++)
				begin
					if(cpha^cpol)
						@(posedge vif.spi_drv_cb.sclk);
					else
						@(negedge vif.spi_drv_cb.sclk);
						 
					vif.spi_drv_cb.miso <= trans.miso[lsb ? i:(7-i) ];
				end 	
			`uvm_info(get_type_name(),$sformatf("data collected from spi driver \n %s", trans.sprint()),UVM_MEDIUM)  
	endtask
				
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		