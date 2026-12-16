class spi_monitor extends uvm_monitor;

	`uvm_component_utils(spi_monitor)
	
	spi_agent_config spi_cfg;
	
	virtual spi_if.SPI_MON_MP vif;
	
	uvm_analysis_port#(spi_trans) spi_port;
	
	bit cpol;
	bit cpha;
	bit lsb;
	bit [7:0] ctrl;
	int bit_idx;

	extern function new(string name = "spi_monitor",uvm_component parent);
	extern function void build_phase(uvm_phase phase);
	extern function void connect_phase(uvm_phase phase);
	extern task run_phase(uvm_phase phase);
	extern task collect_data;

endclass

	function spi_monitor::new(string name = "spi_monitor",uvm_component parent);
		super.new(name,parent);
		spi_port = new("spi_port",this);
	endfunction

	function void spi_monitor::build_phase(uvm_phase phase);
		super.build_phase(phase);
		
		if(!uvm_config_db #(spi_agent_config)::get(this,"","spi_agent_config",spi_cfg))
			`uvm_fatal("spi_cfg","cant get spi_cfg from uvm config db");
	endfunction
	
	function void spi_monitor::connect_phase(uvm_phase phase);
		super.connect_phase(phase);
		vif = spi_cfg.vif;
	endfunction
	
	task spi_monitor::run_phase(uvm_phase phase);
		super.run_phase(phase);
		forever
			begin
				collect_data;
			end
	endtask
	
	task spi_monitor::collect_data;
		spi_trans trans;
		trans = spi_trans::type_id::create("trans");
		
		if(!uvm_config_db #(bit[7:0])::get(this,"","bit[7:0]",ctrl))
			`uvm_fatal("ctrl","canr get ctrl from uvm cfg db")
			
		cpol = ctrl[3];
		cpha = ctrl[2];
		lsb = ctrl[0];
		
		wait(!vif.spi_mon_cb.ss);
		//collect 8 bits
		for(int i = 0; i<8; i++)
			begin
				bit_idx = lsb ? i:(7-i);
				
				//sampling egde
				if(cpha^cpol)
					@(negedge vif.spi_mon_cb.sclk);
				else
					@(posedge vif.spi_mon_cb.sclk);
					
				trans.miso[bit_idx] = vif.spi_mon_cb.miso;
				trans.mosi[bit_idx] = vif.spi_mon_cb.mosi;
				trans.ss = vif.spi_mon_cb.ss;
			end
		
		`uvm_info(get_type_name(),$sformatf("data collected from spi monitor \n %s", trans.sprint()),UVM_MEDIUM)
		spi_port.write(trans);
		
	endtask
		
		
		
		
		
		
		
		
		
	