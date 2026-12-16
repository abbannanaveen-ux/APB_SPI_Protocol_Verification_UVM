class apb_sequence extends uvm_sequence #(apb_trans);

	`uvm_object_utils(apb_sequence)

	extern function new(string name = "apb_sequence");

endclass

	function apb_sequence::new(string name = "apb_sequence");
		super.new(name);
	endfunction 
	
//---------------for lsb---------------------

//cpol cpha 00
class cpol0_cpha0 extends apb_sequence;
	
	`uvm_object_utils(cpol0_cpha0)
	
	bit [7:0] ctrl;
	
	extern function new(string name = "cpol0_cpha0");
	extern task body();
	
endclass

	function cpol0_cpha0::new(string name = "cpol0_cpha0");
		super.new(name);
	endfunction
	
	task cpol0_cpha0::body;
		if(!uvm_config_db #(bit[7:0])::get(m_sequencer,"","bit[7:0]",ctrl))
			`uvm_fatal("ctrl","cant get ctrl from uvm cfg db")
			
		//cr1
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 0; pwrite == 1; pwdata == ctrl;});
			finish_item(req);
		end
		
		//cr2
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr ==1; pwrite ==1; pwdata == 8'b00000000;});
			finish_item(req);
		end
		
		//BR
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 2; pwrite ==1; pwdata == 8'b00000001;});
			finish_item(req);
		end
		
		//DR
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 5; pwrite == 1; pwdata == 8'd55;});
			finish_item(req);
		end
	endtask
			
//cpol cpha 0 1

class cpol0_cpha1 extends apb_sequence;

	`uvm_object_utils(cpol0_cpha1);
	
	bit [7:0] ctrl;
	
	extern function new(string name = "cpol0_cpha1");
	extern task body;
	
endclass

	function cpol0_cpha1::new(string name = "cpol0_cpha1");
		super.new(name);
	endfunction
	
	task cpol0_cpha1::body;
		if(!uvm_config_db #(bit[7:0])::get(m_sequencer,"","bit[7:0]",ctrl))
			`uvm_fatal("ctrl","cant get ctrl from uvm cfg db")
			
		//cr1
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with {paddr == 0; pwrite == 1; pwdata == ctrl;});
			finish_item(req);
		end
		
		//cr2
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 1; pwrite == 1; pwdata == 8'b00000000;});
			finish_item(req);
		end
		
		//BR
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 2; pwrite == 1; pwdata == 8'b00000001;});
			finish_item(req);
		end
		
		//DR
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 5; pwrite == 1; pwdata == 8'd55;});
			finish_item(req);
		end
	endtask
	
//cpol cpha 1 0
	
class cpol1_cpha0 extends apb_sequence;

	`uvm_object_utils(cpol1_cpha0)
	
	bit [7:0] ctrl;
	
	extern function new(string name = "cpol1_cpha0");
	extern task body;
	
endclass

	function cpol1_cpha0::new(string name = "cpol1_cpha0");
		super.new(name);
	endfunction
	
	task cpol1_cpha0::body;
		if(!uvm_config_db #(bit[7:0])::get(m_sequencer,"","bit[7:0]",ctrl))
			`uvm_fatal("ctrl","cant get ctrl from uvm cfg db")
			
		//cr1
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 0; pwrite == 1; pwdata == ctrl;});
			finish_item(req);
		end
		
		//cr2
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 1; pwrite == 1; pwdata == 8'b00000000;});
			finish_item(req);
		end
			
		//BR
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 2; pwrite == 1; pwdata == 8'b00000001;});
			finish_item(req);
		end
			
		//DR
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 5; pwrite == 1; pwdata == 8'd55;});
			finish_item(req);
		end			
	endtask
			
//cpol cpha 1 1

class cpol1_cpha1 extends apb_sequence;

	`uvm_object_utils(cpol1_cpha1)
	
	bit [7:0] ctrl;
	
	extern function new(string name = "cpol1_cpha1");
	extern task body;
	
endclass

	function cpol1_cpha1::new(string name = "cpol1_cpha1");
		super.new(name);
	endfunction
	
	task cpol1_cpha1::body;
		if(!uvm_config_db #(bit[7:0])::get(m_sequencer,"","bit[7:0]",ctrl))
			`uvm_fatal("ctrl","cant get ctrl from uvm cfg db")
			
		//cr1
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 0; pwrite == 1; pwdata == ctrl;});
			finish_item(req);
		end
		
		//cr2
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 1; pwrite == 1; pwdata == 8'b00000000;});
			finish_item(req);
		end
			
		//BR
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 2; pwrite == 1; pwdata == 8'b00000001;});
			finish_item(req);
		end
			
		//DR
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 5; pwrite == 1; pwdata == 8'd55;});
			finish_item(req);
		end			
	endtask
	
//----------------for msb--------------------		
			
//cpol cpha 0 0	
			
class cpol0_cpha0msb extends apb_sequence;
	
	`uvm_object_utils(cpol0_cpha0msb)
	
	bit [7:0] ctrl;
	
	extern function new(string name = "cpol0_cpha0msb");
	extern task body();
	
endclass

	function cpol0_cpha0msb::new(string name = "cpol0_cpha0msb");
		super.new(name);
	endfunction
	
	task cpol0_cpha0msb::body;
		if(!uvm_config_db #(bit[7:0])::get(m_sequencer,"","bit[7:0]",ctrl))
			`uvm_fatal("ctrl","cant get ctrl from uvm cfg db")
			
		//cr1
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 0; pwrite == 1; pwdata == ctrl;});
			finish_item(req);
		end
		
		//cr2
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr ==1; pwrite ==1; pwdata == 8'b00000000;});
			finish_item(req);
		end
		
		//BR
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 2; pwrite ==1; pwdata == 8'b00000001;});
			finish_item(req);
		end
		
		//DR
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 5; pwrite == 1; pwdata == 8'd55;});
			finish_item(req);
		end
	endtask			
			
//cpol cpha 0 1

class cpol0_cpha1msb extends apb_sequence;

	`uvm_object_utils(cpol0_cpha1msb);
	
	bit [7:0] ctrl;
	
	extern function new(string name = "cpol0_cpha1msb");
	extern task body;
	
endclass

	function cpol0_cpha1msb::new(string name = "cpol0_cpha1msb");
		super.new(name);
	endfunction
	
	task cpol0_cpha1msb::body;
		if(!uvm_config_db #(bit[7:0])::get(m_sequencer,"","bit[7:0]",ctrl))
			`uvm_fatal("ctrl","cant get ctrl from uvm cfg db")
			
		//cr1
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with {paddr == 0; pwrite == 1; pwdata == ctrl;});
			finish_item(req);
		end
		
		//cr2
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 1; pwrite == 1; pwdata == 8'b00000000;});
			finish_item(req);
		end
		
		//BR
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 2; pwrite == 1; pwdata == 8'b00000001;}); 
		end
		
		//DR
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 5; pwrite == 1; pwdata == 8'd55;});
			finish_item(req);
		end
	endtask
	
//cpol cpha 1 0
	
class cpol1_cpha0msb extends apb_sequence;

	`uvm_object_utils(cpol1_cpha0msb)
	
	bit [7:0] ctrl;
	
	extern function new(string name = "cpol1_cpha0msb");
	extern task body;
	
endclass

	function cpol1_cpha0msb::new(string name = "cpol1_cpha0msb");
		super.new(name);
	endfunction
	
	task cpol1_cpha0msb::body;
		if(!uvm_config_db #(bit[7:0])::get(m_sequencer,"","bit[7:0]",ctrl))
			`uvm_fatal("ctrl","cant get ctrl from uvm cfg db")
			
		//cr1
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 0; pwrite == 1; pwdata == ctrl;});
			finish_item(req);
		end
		
		//cr2
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 1; pwrite == 1; pwdata == 8'b00000000;});
			finish_item(req);
		end
			
		//BR
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 2; pwrite == 1; pwdata == 8'b00000001;});
			finish_item(req);
		end
			
		//DR
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 5; pwrite == 1; pwdata == 8'd55;});
			finish_item(req);
		end			
	endtask
			
//cpol cpha 1 1

class cpol1_cpha1msb extends apb_sequence;

	`uvm_object_utils(cpol1_cpha1msb)
	
	bit [7:0] ctrl;
	
	extern function new(string name = "cpol1_cpha1msb");
	extern task body;
	
endclass

	function cpol1_cpha1msb::new(string name = "cpol1_cpha1msb");
		super.new(name);
	endfunction
	
	task cpol1_cpha1msb::body;
		if(!uvm_config_db #(bit[7:0])::get(m_sequencer,"","bit[7:0]",ctrl))
			`uvm_fatal("ctrl","cant get ctrl from uvm cfg db")
			
		//cr1
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 0; pwrite == 1; pwdata == ctrl;});
			finish_item(req);
		end
		
		//cr2
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 1; pwrite == 1; pwdata == 8'b00000000;});
			finish_item(req);
		end
			
		//BR
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 2; pwrite == 1; pwdata == 8'b00000001;});
			finish_item(req);
		end
			
		//DR
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 5; pwrite == 1; pwdata == 8'd55;});
			finish_item(req);
		end			
	endtask			
			
//reset seq

class reset_seq extends apb_sequence;

	`uvm_object_utils(reset_seq)
	
	bit [7:0] ctrl;
	
	extern function new(string name = "reset_seq");
	extern task body;
	
endclass

	function reset_seq::new(string name = "reset_seq");
		super.new(name);
	endfunction
	
	task reset_seq::body;
		if(!uvm_config_db #(bit[7:0])::get(null,"","bit[7:0]",ctrl))
			`uvm_fatal("ctrl","cant get ctrl from uvm cfg db")
			
		//cr1
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 0; pwrite == 1; pwdata == ctrl;});
			finish_item(req);
		end 
					
		//cr2
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 1; pwrite == 1; pwdata == 8'b00000000;});
			finish_item(req);
		end
			
		//BR
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 2; pwrite == 1; pwdata == 8'b00000001;});
			finish_item(req);
		end
			
		//DR
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 5; pwrite == 1; pwdata == 8'd55;});
			finish_item(req);
		end			
	endtask		
			
class low_power_mode extends apb_sequence;

	`uvm_object_utils(low_power_mode)
	
	bit [7:0] ctrl;
	
	extern function new(string name = "low_power_mode");
	extern task body;
	
endclass

	function low_power_mode::new(string name = "low_power_mode");
		super.new(name);
	endfunction	
		
	task low_power_mode::body;
		if(!uvm_config_db #(bit[7:0])::get(null,"","bit[7:0]",ctrl))
			`uvm_fatal("ctrl","cant get ctrl from uvm cfg db")
		
		//cr1	
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 0; pwrite == 1; pwdata == ctrl;});
			finish_item(req);
		end 
					
		//cr2
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 1; pwrite == 1; pwdata == 8'b00000010;});
			finish_item(req);
		end
			
		//BR
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 2; pwrite == 1; pwdata == 8'b00000001;});
			finish_item(req);
		end
			
		//DR
		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize with { paddr == 5; pwrite == 1; pwdata == 8'd55;});
			finish_item(req);
		end	
	endtask
			
class apb_read extends apb_sequence;

	`uvm_object_utils(apb_read)

	function new(string name="apb_read");
		super.new(name);
	endfunction
	
	task body();
		

		begin
			req = apb_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize() with {paddr==5;pwrite==0;});
			finish_item(req);
		end
	endtask


endclass			
			
			
			
			
			
			
			
			
			
			
			
			
			
			
		