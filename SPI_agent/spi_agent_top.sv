class spi_agent_top extends uvm_env;

	`uvm_component_utils(spi_agent_top)
	
	spi_agent spi_agth[];
	apb_spi_env_config env_cfg;
	
	extern function new(string name = "spi_agent_top",uvm_component parent);
	extern function void build_phase(uvm_phase phase);
	
endclass

	function spi_agent_top::new(string name = "spi_agent_top",uvm_component parent);
		super.new(name,parent);
	endfunction
	
	function void spi_agent_top::build_phase(uvm_phase phase);
		super.build_phase(phase);
		
		if(!uvm_config_db #(apb_spi_env_config)::get(this,"","apb_spi_env_config",env_cfg))
			`uvm_fatal("env_cfg","cant get env_cfg from uvm config db")
			
		spi_agth = new[env_cfg.no_of_duts];
		foreach(spi_agth[i])
			begin
				uvm_config_db #(spi_agent_config)::set(this, $sformatf("spi_agth[%0d]*",i) , "spi_agent_config",env_cfg.spi_cfg[i]);
				
				spi_agth[i] = spi_agent::type_id::create($sformatf("spi_agth[%0d]",i) ,this);
			end
	endfunction

		
	
	