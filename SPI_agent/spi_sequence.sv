class spi_sequence extends uvm_sequence #(spi_trans);

	`uvm_object_utils(spi_sequence)

	extern function new(string name = "spi_sequence");

endclass

	function spi_sequence::new(string name = "spi_sequence");
		super.new(name);
	endfunction 
	
class miso_seq extends spi_sequence;

	`uvm_object_utils(miso_seq)
	
	extern function new(string name = "miso_seq");
	extern task body;
	
endclass

	function miso_seq::new(string name = "miso_seq");
		super.new(name);
	endfunction
	
	task miso_seq::body;
		begin
			req = spi_trans::type_id::create("req");
			start_item(req);
			assert(req.randomize()); 		
			finish_item(req);
		end
	endtask
