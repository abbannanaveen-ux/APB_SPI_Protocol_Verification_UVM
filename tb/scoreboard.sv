class scoreboard extends uvm_scoreboard;

	`uvm_component_utils(scoreboard)
	
	uvm_tlm_analysis_fifo #(apb_trans) fifo_apbh;
	uvm_tlm_analysis_fifo #(spi_trans) fifo_spih;
	
	apb_trans apb_xtn;
	spi_trans spi_xtn;
	
	apb_trans apb_cov_xtn;
	spi_trans spi_cov_xtn;
	
	covergroup apb_cov_grp;
		APB_PRESETN:coverpoint apb_cov_xtn.presetn{bins rst = {0,1};}
		APB_WRITE:coverpoint apb_cov_xtn.pwrite{bins pwrite = {0,1};}
		APB_SEL:coverpoint apb_cov_xtn.psel{bins psel = {0,1};}
		APB_PENABLE:coverpoint apb_cov_xtn.penable{bins penable = {0,1};}
		APB_ADDR:coverpoint apb_cov_xtn.paddr{bins paddr[] = {0,1,2,5};}
		APB_PWDATA:coverpoint apb_cov_xtn.pwdata{bins pwdata = {[1:1000]};}
		APB_PRDATA:coverpoint apb_cov_xtn.prdata{bins prdata = {[1:1000]};}
		APB_PREADY:coverpoint apb_cov_xtn.pready{bins pready = {0,1};}
		APB_PSLVERR:coverpoint apb_cov_xtn.pslverr{bins pslverr = {0,1};}
	endgroup
		
	covergroup spi_cov_grp;
		SPI_SCLK:coverpoint spi_cov_xtn.sclk{bins sclk = {0,1};}
		SPI_SS:coverpoint spi_cov_xtn.ss{bins ss = {0,1};}
		SPI_MOSI:coverpoint spi_cov_xtn.mosi{bins mosi = {[1:1000]};}
		SPI_MISO:coverpoint spi_cov_xtn.miso{bins miso = {[1:1000]};}
		SPI_INTERRUPT_REQ:coverpoint spi_cov_xtn.spi_interrupt_req{bins spi_interr = {0,1};}
	endgroup
	
	extern function new(string name = "scoreboard",uvm_component parent);
	extern task run_phase(uvm_phase phase);
	extern task compare_data;
	
endclass

	function scoreboard::new(string name = "scoreboard",uvm_component parent);
		super.new(name,parent);
		fifo_apbh = new("fifo_apbh",this);
		fifo_spih = new("fifo_spih",this);
		apb_cov_grp = new;
		spi_cov_grp = new;
		
	endfunction
	
	task scoreboard::run_phase(uvm_phase phase);
		super.run_phase(phase);
		fork
			forever
			begin
				fifo_apbh.get(apb_xtn);
				apb_cov_xtn = new apb_xtn;
				apb_cov_grp.sample();
				compare_data;
			end
			
			forever
			begin
				fifo_spih.get(spi_xtn);
				spi_cov_xtn = new spi_xtn;
				spi_cov_grp.sample();
				compare_data;
			end
		join
	endtask
	
	task scoreboard::compare_data;
	
		wait(apb_xtn != null);
		wait(spi_xtn != null);
		
			if(apb_xtn.pwrite==1'b1 && apb_xtn.paddr==3'd5)
			begin
				if(apb_xtn.pwdata == spi_xtn.mosi)
				begin
					`uvm_info("SCOREBOARD_APB","This pwdata and mosi is matched",UVM_LOW)	
				end
				else 
					`uvm_info("SCOREBOARD_APB","This pwdata and mosi is NOT matched",UVM_LOW)

			end
			else if(apb_xtn.pwrite==1'b0 && apb_xtn.paddr==3'd5)
			begin
				if(apb_xtn.prdata == spi_xtn.miso)
					 `uvm_info("SCOREBOARD_SPI","This prdata and miso is matched",UVM_LOW)
				else
					`uvm_info("SCOREBOARD_SPI","This prdata and miso is NOT matched",UVM_LOW)
			end
	endtask
	
	
	
	
	
	
	
	
			
	
	
	
	
	
	
	
	