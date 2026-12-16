class apb_agent_top extends uvm_env;

	`uvm_component_utils(apb_agent_top)
	
	apb_agent apb_agth[];
	apb_spi_env_config env_cfg;
	
	extern function new(string name = "apb_agent_top",uvm_component parent);
	extern function void build_phase(uvm_phase phase);
	
endclass

	function apb_agent_top::new(string name = "apb_agent_top",uvm_component parent);
		super.new(name,parent);
	endfunction
	
	function void apb_agent_top::build_phase(uvm_phase phase);
		super.build_phase(phase);
		
		if(!uvm_config_db #(apb_spi_env_config)::get(this,"","apb_spi_env_config",env_cfg))
			`uvm_fatal("env_cfg","cant get env_cfg from uvm config db")
			
		apb_agth = new[env_cfg.no_of_duts];
		foreach(apb_agth[i])
			begin
				uvm_config_db #(apb_agent_config)::set(this, $sformatf("apb_agth[%0d]*",i) , "apb_agent_config",env_cfg.apb_cfg[i]);
				
				apb_agth[i] = apb_agent::type_id::create($sformatf("apb_agth[%0d]",i) ,this);
			end
	endfunction

		
	
	