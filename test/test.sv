class test extends uvm_test;

	`uvm_component_utils(test)
	
	apb_spi_env envh;
	apb_spi_env_config env_cfg;
	
	apb_agent_config apb_cfg[];
	spi_agent_config spi_cfg[];
	
	int no_of_duts = 1;
	
	int has_scoreboard = 1;
	bit has_apb_agent = 1;
	bit has_spi_agent = 1;
	bit [7:0] crtl = 8'b1111_1111;
	
	extern function new(string name = "test",uvm_component parent);
	extern function void build_phase(uvm_phase phase);
	extern function void config_apb_spi;
	extern function void end_of_elaboration_phase(uvm_phase phase);
	
		
endclass

	function test::new(string name = "test",uvm_component parent);
		super.new(name,parent);
	endfunction
	
	function void test::build_phase(uvm_phase phase);
		super.build_phase(phase);
		
		env_cfg = apb_spi_env_config::type_id::create("env_cfg");
		
		if(has_apb_agent)
		env_cfg.apb_cfg = new[no_of_duts];
		
		if(has_spi_agent)
		env_cfg.spi_cfg = new[no_of_duts];
		
		config_apb_spi;
		
		uvm_config_db #(apb_spi_env_config)::set(this,"*","apb_spi_env_config",env_cfg);
		
		envh = apb_spi_env::type_id::create("envh",this);
		
		
	endfunction
	
	function void test::config_apb_spi;
		
		env_cfg.no_of_duts = no_of_duts;
		env_cfg.has_scoreboard = has_scoreboard;
		env_cfg.has_apb_agent = has_apb_agent;
		env_cfg.has_spi_agent = has_spi_agent;
		
		if(has_apb_agent)
			begin
				apb_cfg = new[no_of_duts];
				foreach(apb_cfg[i])
					begin
						apb_cfg[i] = apb_agent_config::type_id::create($sformatf("apb_cfg[%0d]",i));
						
						if(!uvm_config_db #(virtual apb_if)::get(this,"","apb_if",apb_cfg[i].vif))
							`uvm_fatal("apb_cfg[i].vif","cant get interface from top ")
							
						apb_cfg[i].is_active = UVM_ACTIVE;
						
						env_cfg.apb_cfg[i] = apb_cfg[i];
					end
			end
			
			
		if(has_spi_agent)
			begin
				spi_cfg = new[no_of_duts];
				foreach(spi_cfg[i])
					begin
						spi_cfg[i] = spi_agent_config::type_id::create($sformatf("spi_cfg[%0d]",i));
						
						if(!uvm_config_db #(virtual spi_if)::get(this,"","spi_if",spi_cfg[i].vif))
							`uvm_fatal("spi_cfg[i].vif","cant get interface from top ")
							
						spi_cfg[i].is_active = UVM_ACTIVE;
						
						env_cfg.spi_cfg[i] = spi_cfg[i];
					end
			end
	endfunction
			
	function void test::end_of_elaboration_phase(uvm_phase phase);
		super.end_of_elaboration_phase(phase);
		uvm_top.print_topology;
	endfunction
					

//------------testcases-------------
//for lsb

//cpol0_cpha0
class cpol0_cpha0_test extends test;

	`uvm_component_utils(cpol0_cpha0_test)
	
	cpol0_cpha0 seq00lsb;
	miso_seq miso_sq;
	apb_read read_seq;
	
	bit[7:0] ctrl = 8'b00010001;
	
	extern function new(string name = "cpol0_cpha0_test",uvm_component parent);
	extern function void build_phase(uvm_phase phase);
	extern task run_phase(uvm_phase phase);
	
endclass 

	function cpol0_cpha0_test::new(string name = "cpol0_cpha0_test",uvm_component parent);	
		super.new(name,parent);
	endfunction			
					
	function void cpol0_cpha0_test::build_phase(uvm_phase phase);
		super.build_phase(phase);
		
		uvm_config_db #(bit[7:0])::set(this,"*","bit[7:0]",ctrl);
					
	endfunction
			
	task cpol0_cpha0_test::run_phase(uvm_phase phase);
		super.run_phase(phase);
		
			seq00lsb = cpol0_cpha0::type_id::create("seq00lsb");
			miso_sq = miso_seq::type_id::create("miso_sq");
			read_seq = apb_read::type_id::create("read_seq");
		
			phase.raise_objection(this);
			
			foreach(envh.apb_top.apb_agth[i])
				seq00lsb.start(envh.apb_top.apb_agth[i].seqrh);
			foreach(envh.spi_top.spi_agth[i])
				miso_sq.start(envh.spi_top.spi_agth[i].seqrh);
			#1000;
			foreach(envh.apb_top.apb_agth[i])
				read_seq.start(envh.apb_top.apb_agth[i].seqrh);
				
			phase.drop_objection(this);
			
	endtask		
					
//cpol0_cpha1
class cpol0_cpha1_test extends test;

	`uvm_component_utils(cpol0_cpha1_test)
	
	cpol0_cpha1 seq01lsb;
	miso_seq miso_sq;
	apb_read read_seq;
	
	bit[7:0] ctrl = 8'b00010101;
	
	extern function new(string name = "cpol0_cpha1_test",uvm_component parent);
	extern function void build_phase(uvm_phase phase);
	extern task run_phase(uvm_phase phase);
	
endclass 

	function cpol0_cpha1_test::new(string name = "cpol0_cpha1_test",uvm_component parent);	
		super.new(name,parent);
	endfunction			
					
	function void cpol0_cpha1_test::build_phase(uvm_phase phase);
		super.build_phase(phase);
		
		uvm_config_db #(bit[7:0])::set(this,"*","bit[7:0]",ctrl);
					
	endfunction
			
	task cpol0_cpha1_test::run_phase(uvm_phase phase);
		super.run_phase(phase);
		
			seq01lsb = cpol0_cpha1::type_id::create("seq01lsb");
			miso_sq = miso_seq::type_id::create("miso_sq");
			read_seq = apb_read::type_id::create("read_seq");
			
			phase.raise_objection(this);
			
			foreach(envh.apb_top.apb_agth[i])
				seq01lsb.start(envh.apb_top.apb_agth[i].seqrh);
			foreach(envh.spi_top.spi_agth[i])
				miso_sq.start(envh.spi_top.spi_agth[i].seqrh);
			#1000;
			foreach(envh.apb_top.apb_agth[i])
				read_seq.start(envh.apb_top.apb_agth[i].seqrh);
				
			phase.drop_objection(this);
	endtask					

//cpol1_cpha0					
class cpol1_cpha0_test extends test;

	`uvm_component_utils(cpol1_cpha0_test)
	
	cpol1_cpha0 seq10lsb;
	miso_seq miso_sq;
	apb_read read_seq;
	
	bit[7:0] ctrl = 8'b00011001;
	
	extern function new(string name = "cpol1_cpha0_test",uvm_component parent);
	extern function void build_phase(uvm_phase phase);
	extern task run_phase(uvm_phase phase);
				
endclass					
					
	function cpol1_cpha0_test::new(string name = "cpol1_cpha0_test",uvm_component parent);	
		super.new(name,parent);
	endfunction			
					
	function void cpol1_cpha0_test::build_phase(uvm_phase phase);
		super.build_phase(phase);
		
		uvm_config_db #(bit[7:0])::set(this,"*","bit[7:0]",ctrl);
					
	endfunction
			
	task cpol1_cpha0_test::run_phase(uvm_phase phase);
		super.run_phase(phase);
		
			seq10lsb = cpol1_cpha0::type_id::create("seq10lsb");
			miso_sq = miso_seq::type_id::create("miso_sq");
			read_seq = apb_read::type_id::create("read_seq");
		
			phase.raise_objection(this);
			
			foreach(envh.apb_top.apb_agth[i])
				seq10lsb.start(envh.apb_top.apb_agth[i].seqrh);
			foreach(envh.spi_top.spi_agth[i])
				miso_sq.start(envh.spi_top.spi_agth[i].seqrh);
			#1000;
			foreach(envh.apb_top.apb_agth[i])
				read_seq.start(envh.apb_top.apb_agth[i].seqrh);
				
			phase.drop_objection(this);
	endtask				
					
//cpol1_cpha1
class cpol1_cpha1_test extends test;

	`uvm_component_utils(cpol1_cpha1_test)
	
	cpol1_cpha1 seq11lsb;
	miso_seq miso_sq;
	apb_read read_seq;
	
	bit[7:0] ctrl = 8'b00011101;
	
	extern function new(string name = "cpol1_cpha1_test",uvm_component parent);
	extern function void build_phase(uvm_phase phase);
	extern task run_phase(uvm_phase phase);
				
endclass					
					
	function cpol1_cpha1_test::new(string name = "cpol1_cpha1_test",uvm_component parent);	
		super.new(name,parent);
	endfunction			
					
	function void cpol1_cpha1_test::build_phase(uvm_phase phase);
		super.build_phase(phase);
		
		uvm_config_db #(bit[7:0])::set(this,"*","bit[7:0]",ctrl);
					
	endfunction
			
	task cpol1_cpha1_test::run_phase(uvm_phase phase);
		super.run_phase(phase);
		
			seq11lsb = cpol1_cpha1::type_id::create("seq11lsb");
			miso_sq = miso_seq::type_id::create("miso_sq");
			read_seq = apb_read::type_id::create("read_seq");
		
			phase.raise_objection(this);
			
			foreach(envh.apb_top.apb_agth[i])
				seq11lsb.start(envh.apb_top.apb_agth[i].seqrh);
			foreach(envh.spi_top.spi_agth[i])
				miso_sq.start(envh.spi_top.spi_agth[i].seqrh);
			#1000;
			foreach(envh.apb_top.apb_agth[i])
				read_seq.start(envh.apb_top.apb_agth[i].seqrh);
				
			phase.drop_objection(this);
	endtask						
					
//for msb

//cpol0_cpha0
class cpol0_cpha0_msb_test extends test;

	`uvm_component_utils(cpol0_cpha0_msb_test)
	
	cpol0_cpha0msb seq00msb;
	miso_seq miso_sq;
	apb_read read_seq;
	
	bit[7:0] ctrl = 8'b00010000;
	
	extern function new(string name = "cpol0_cpha0_msb_test",uvm_component parent);
	extern function void build_phase(uvm_phase phase);
	extern task run_phase(uvm_phase phase);
	
endclass 

	function cpol0_cpha0_msb_test::new(string name = "cpol0_cpha0_msb_test",uvm_component parent);	
		super.new(name,parent);
	endfunction			
					
	function void cpol0_cpha0_msb_test::build_phase(uvm_phase phase);
		super.build_phase(phase);
		
		uvm_config_db #(bit[7:0])::set(this,"*","bit[7:0]",ctrl);
					
	endfunction
			
	task cpol0_cpha0_msb_test::run_phase(uvm_phase phase);
		super.run_phase(phase);
		
			seq00msb = cpol0_cpha0msb::type_id::create("seq00msb");
			miso_sq = miso_seq::type_id::create("miso_sq");
			read_seq = apb_read::type_id::create("read_seq");
		
			phase.raise_objection(this);
			
			foreach(envh.apb_top.apb_agth[i])
				seq00msb.start(envh.apb_top.apb_agth[i].seqrh);
			foreach(envh.spi_top.spi_agth[i])
				miso_sq.start(envh.spi_top.spi_agth[i].seqrh);
			#1000;
			foreach(envh.apb_top.apb_agth[i])
				read_seq.start(envh.apb_top.apb_agth[i].seqrh);
				
			phase.drop_objection(this);
			
	endtask					
					
					
					
					
					
					
					
					
					
					
					
					
					
					
					
					
					
					
					
					
							
							
							
							
							
							
							
							
							
							
							
							
							
							
							
							
							
							
							
	