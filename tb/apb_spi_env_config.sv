class apb_spi_env_config extends uvm_object;

	`uvm_object_utils(apb_spi_env_config)
	
	apb_agent_config apb_cfg[];
	spi_agent_config spi_cfg[];
	
	
	int has_scoreboard = 1;
	bit has_apb_agent = 1;
	bit has_spi_agent = 1;
	
	int no_of_duts = 1;
	
	extern function new(string name = "apb_spi_env_config");
	
endclass

	function apb_spi_env_config::new(string name = "apb_spi_env_config");
		super.new(name);
	endfunction
	
	