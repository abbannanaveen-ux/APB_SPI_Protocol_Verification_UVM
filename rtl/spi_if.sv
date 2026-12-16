interface spi_if(input bit clk);

	bit sclk;
	logic ss;
	logic mosi;
	logic miso;
	logic spi_interrupt_req;
	
	clocking spi_drv_cb@(posedge clk);
		default input #1 output #1;
		
		input sclk;
		input ss;
		input mosi;
		output miso;
		
	endclocking
	
	clocking spi_mon_cb@(posedge clk);
		default input #1 output #1;
		
		input sclk;
		input ss;
		input mosi;
		input miso;
	
	endclocking
	
	modport SPI_DRV_MP(clocking spi_drv_cb);
	modport SPI_MON_MP(clocking spi_mon_cb);
	
endinterface