class apb_spi_env extends uvm_env;

	`uvm_component_utils(apb_spi_env)
	
	apb_agent_top apb_top;
	spi_agent_top spi_top;
	
	apb_spi_env_config env_cfg;
	
	scoreboard sb[];
	
	extern function new(string name = "apb_spi_env",uvm_component parent);
	extern function void build_phase(uvm_phase phase);
	extern function void connect_phase(uvm_phase phase);
	
endclass

	function apb_spi_env::new(string name = "apb_spi_env",uvm_component parent);
		super.new(name,parent);
	endfunction
	
	function void apb_spi_env::build_phase(uvm_phase phase);
		super.build_phase(phase);
		
		if(!uvm_config_db #(apb_spi_env_config)::get(this,"","apb_spi_env_config",env_cfg))
			`uvm_fatal("env_cfg","cant get env_cfg from uvm config db")
			
		if(env_cfg.has_scoreboard)
			begin
				sb = new[env_cfg.no_of_duts];
				foreach(sb[i])
					begin
						sb[i] = scoreboard::type_id::create($sformatf("sb[%0d]",i) , this);
					end
			end
			
		if(env_cfg.has_apb_agent)
			apb_top = apb_agent_top::type_id::create("apb_agent_top",this);
			
		if(env_cfg.has_spi_agent)
			spi_top = spi_agent_top::type_id::create("spi_agent_top",this);
			
	endfunction
	
	
	function void apb_spi_env::connect_phase(uvm_phase phase);
	    super.connect_phase(phase);
	     if(env_cfg.has_scoreboard)
	       begin
		  foreach(apb_top.apb_agth[i])
		         apb_top.apb_agth[i].monh.apb_port.connect(sb[i].fifo_apbh.analysis_export);
		  foreach(spi_top.spi_agth[i])
		         spi_top.spi_agth[i].monh.spi_port.connect(sb[i].fifo_spih.analysis_export);
	       end
	endfunction