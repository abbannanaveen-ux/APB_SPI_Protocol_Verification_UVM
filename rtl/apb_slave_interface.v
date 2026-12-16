module apb_slave_interface (pclk,presetn,paddr,pwrite,psel,penable,pwdata,ss,miso_data,recieve_data,tip,pr_data,mstr,cpol,cpha,lsbfe,spiswai,sppr,spr,spi_interrupt_req,pready,pslverr,send_data,mosi_data,spi_mode);
input pclk,presetn,pwrite,psel,penable,ss,recieve_data,tip;
input[2:0]paddr;
input[7:0]pwdata,miso_data;
output mstr,cpol,cpha,lsbfe,spiswai,pready,pslverr;
output reg spi_interrupt_req;
output reg send_data;
output[2:0]sppr,spr;
output reg [7:0]pr_data;
output reg [1:0]spi_mode;
output reg[7:0]mosi_data;
wire wr_enable,rd_enable;
wire sptef,modf,spif,spie,sptie,ssoe,spe;
wire [7:0]spi_sr;
reg[7:0]spi_cr1,spi_cr2,spi_br,spi_dr;
parameter cr2_mask=8'b00011011;
parameter br_mask=8'b01110111;
parameter idle=3'b011;
  parameter setup=3'b100;
  parameter access=3'b101;
  parameter spi_run=2'b00;
  parameter spi_wait=2'b01;
  parameter spi_stop=2'b10;
  reg[2:0]state,next_state;
  reg [1:0]next_state_spi;
//logic for control register1
always@(posedge pclk or negedge presetn)
begin
	if(!presetn)
		spi_cr1<=8'h04;
	else if(wr_enable)
	begin
		if(paddr==3'b000)
			spi_cr1<=pwdata;
		else
			spi_cr1<=spi_cr1;
	end
	else
		spi_cr1<=spi_cr1;
end

//logic for control register 2
always@(posedge pclk or negedge presetn)
begin
	if(!presetn)
		spi_cr2<=8'b0;
	else if(wr_enable)
	begin
		if(paddr==3'b001)
			spi_cr2<=(pwdata&cr2_mask);
		else
			spi_cr2<=spi_cr2;
	end
	else 
		spi_cr2<=spi_cr2;
end

//logic for baudrate register
always@(posedge pclk or negedge presetn)
begin
	if(!presetn)
		spi_br<=8'h00;
	else if(wr_enable)
	begin
		if(paddr==3'b010)
			spi_br<=(pwdata&br_mask);
		else
			spi_br<=spi_br;
	end
	else
		spi_br<=spi_br;
end

// logic for status register
assign spi_sr=presetn?8'b00100000:{spif,1'b0,sptef,modf,4'b0};
//logic for data register
always@(posedge pclk or negedge presetn)
begin
	if(!presetn)
		spi_dr<=8'b0;
	else if(wr_enable)
	begin
		if(paddr==3'b101)
			spi_dr<=pwdata;
		else
			spi_dr<=spi_dr;
	end
	else if(!wr_enable)
	begin
		if(((spi_mode==2'b01)||(spi_mode==2'b00))&&(spi_dr!=miso_data)&&(spi_dr==pwdata))
			spi_dr<=8'b0;
		else if(((spi_mode==2'b00)||spi_mode==2'b01)&&recieve_data)
			spi_dr<=miso_data;
		else
			spi_dr<=spi_dr;
	end
end
//logic for send data
always@(posedge pclk or negedge presetn)
begin
	if(!presetn)
		send_data<=1'b0;
	else if(!wr_enable)
	begin
		if(((spi_mode==2'b01)||(spi_mode==2'b00))&&(spi_dr!==miso_data)&&(spi_dr==pwdata))
			send_data<=1'b1;
		else 
			send_data<=1'b0;
	end
end
//logic for mosi data
always@(posedge pclk or negedge presetn)
begin
	if(!presetn)
		mosi_data<=8'h0;
	else if(((spi_mode==2'b01)||(spi_mode==2'b00))&&(spi_dr!=miso_data)&&(spi_dr==pwdata))
	   mosi_data<=spi_dr;
   else
	   mosi_data<=mosi_data;
   end
//logic for pr_data
always@(rd_enable)
begin
	if(rd_enable)
	begin
		case(paddr)
			3'b000:pr_data=spi_cr1;
			3'b001:pr_data=spi_cr2;
			3'b010:pr_data=spi_br;
			3'b011:pr_data=spi_sr;
			3'b101:pr_data=spi_dr;
			default:pr_data=8'b0;
		endcase
	end
	else
		pr_data=8'b0;
end
//logic for spi interrupt request
always@(posedge pclk or negedge presetn)
begin
	if(!((!spie)&&(!sptie)))
	begin
		if((!sptie)&&(spie))
			spi_interrupt_req<=(spif||modf);
		else 
		begin
			if((!spie)&&(sptie))
				spi_interrupt_req<=sptef;
			else
				spi_interrupt_req<=(spif||modf||sptef);
		end
	end
	else
		spi_interrupt_req<=1'b0;

end


// logic for assigns
assign sptef=(spi_dr==8'b0)? 1'b1:1'b0;
assign spif=(spi_dr!=8'b0)? 1'b1:1'b0;
assign modf=((!ss)&&(!ssoe)&&(mstr)&&(modf));
assign spiswai=spi_cr2[1];
assign sppr=spi_br[6:4];
assign spr=spi_br[2:0];
assign ssoe=spi_cr1[1];
assign mstr=spi_cr1[4];
assign cpol=spi_cr1[3];
assign cpha=spi_cr1[2];
assign lsbfe=spi_cr1[0];
assign spie=spi_cr1[7];
assign spe=spi_cr1[6];
assign sptie=spi_cr1[5];
assign modfen=spi_cr2[4];
assign pslverr=(state==access)?(~tip):1'b0;
assign pready=(state==access)?1'b1:1'b0;
assign wr_enable=((pwrite)&&(state==access))?1'b1:1'b0;
assign rd_enable=((~pwrite)&&(state==access))?1'b1:1'b0;


//logic for apb slave inrterface

 always@(posedge pclk or negedge presetn)
 begin
	 if(!presetn)
		 state<=idle;
	 else
		 state<=next_state;
 end
always@(*)
begin
	case(state)
		idle:begin
			if(psel&&!penable)
				next_state=setup;
			else
				next_state=idle;
		end
		setup :
		begin
			if(psel&&penable)
				next_state=access;
			else
				next_state=setup;
		end
		access:
		begin
			if(psel)
				next_state=setup;
			else
				next_state=idle;
		end
		default next_state=idle;
	endcase
end
//logic for spi mode
 always@(posedge pclk )
 begin
	 if(!presetn)
		 spi_mode<=spi_run;
	 else
		 spi_mode<=next_state_spi;
 end
always@(*)
begin
	case(spi_mode)
		spi_run:begin
			if(!spe)
				next_state_spi=spi_wait;
			else
				next_state_spi=spi_run;
		end
		spi_wait:
		begin
			next_state_spi=spi_run;
			if(spiswai)
				next_state_spi=spi_stop;
			else
				next_state_spi=spi_wait;
		end
		spi_stop:
		begin
			if(!spiswai)
				next_state_spi=spi_wait;
			else if(spe)
				next_state_spi=spi_run;
		end
		default next_state_spi=spi_stop;
	endcase
end
endmodule


/*module apb_slave_interface(
	input pclk,presetn,
	input [2:0]paddr,
	input pwrite,psel,penable,ss,
	input [7:0]pw_data,data_miso,
	input receive_data,tip,

	output reg [7:0] pr_data,
	output mstr,cpol,cpha,lsbfe,spiswai,
	output [2:0]sppr,spr,
	output reg spi_interrupt_request,send_data,
	output	pready,pslv_err,
	output reg [7:0]data_mosi,
	output  [1:0]spi_mode);

	wire wr_enb,rd_enb;
	wire spie,spe,sptie,modf_en,ss_oe,spif,sptef,modf;
	//wire [7:0]SPI_SR;
	
	parameter CR2_mask=8'b00011011;
		  BR_mask=8'b01110111;
	reg [7:0] SPI_CR1, SPI_CR2, SPI_BR, SPI_SR, SPI_DR;
	
	reg [1:0]present,next_state;

	parameter IDLE=2'b00,
		 SETUP=2'b01,
		ENABLE=2'b10;

	parameter spi_run=2'b00,
		  spi_wait=2'b01,
		  spi_stop=2'b10;

	 reg [1:0]present1,next_state1;

	 //logic for outputs of APB slave interface from all the SPI registers
	 assign mstr = SPI_CR1[4];

	 assign cpol = SPI_CR1[3];

	 assign cpha = SPI_CR1[2];

	 assign lsbfe = SPI_CR1[0];

	 assign spie = SPI_CR1[7];

	 assign spe = SPI_CR1[6];

	 assign sptie = SPI_CR1[5];

	 assign modf_en = SPI_CR2[4];

	 assign spiswai = SPI_CR2[1];

	 assign sppr = SPI_BR[6:4];

	 assign spr = SPI_BR[2:0];

	 assign ss_oe = SPI_CR1[1];

	 //logic for FSM of SPI_modes  
	 //sequential logic for present state
	 always@(posedge pclk or negedge presetn)
	 begin
		 if(!presetn)
			 present1<=spi_run;
		 else
			 present1<=next_state1;
	 end
	 //combinational logic for the next_state1 
	 always@(*)
	 begin
		next_state1=spi_run;
		 case(present1)
			 spi_run: begin if(!spe)
					 	next_state1=spi_wait;
				   	 else
					 	next_state1=spi_run;
				end
				 
				 spi_wait:begin
					// if(!spe)
					 //	next_state1=spi_wait;
				  	 if(spe)
					 	next_state1=spi_run;
				  	 else if(spiswai)
					 	next_state1=spi_stop;
				  	 else
					 	next_state1=spi_wait;
			 end
				 spi_stop: begin
					  if(spe)
					 	next_state1=spi_run;
				  	  else if(!spiswai)
					 	next_state1=spi_wait;
				       	  else
					 	next_state1=spi_stop;
				end
			         default: next_state1=spi_run;
		endcase
	end
	//output logic for SPI mode FSM
	assign spi_mode = (present1==spi_run) ? 2'b00:
			    (present1==spi_wait) ? 2'b01 : 2'b10;
//-----------------------End of SPI mode FSM ---------------------------------//
///----------------------------------------------/-----------------------//
	  
	//logic for FSM of APB controller
	//sequential logic for present state
	always@(posedge pclk or negedge presetn)
	begin
		if(!presetn)
			present<=IDLE;
		else
			present<=next_state;
	end
	//logic for combinational next_state 
	always@(*)
	begin
		next_state=IDLE;
		case(present)
			IDLE:begin
				if(psel && !penable)
					next_state=SETUP;
				else
					next_state=IDLE;
			     end

			SETUP:begin
				if(psel && penable)
					next_state=ENABLE;
				else if(psel && !penable)
					next_state=SETUP;
				else
					next_state=IDLE;
			      end
			ENABLE:begin
				if(psel)
					next_state=SETUP;
				else
					next_state=IDLE;
			       end
			 default: next_state=IDLE;
		 endcase
	 end
	//outputs for APB based FSM 
	 assign pready = (present==ENABLE) ? 1'b1:1'b0;
	 assign pslv_err = (present==ENABLE) ? ~tip:1'b0;
	 assign wr_enb = ((pwrite) && (present==ENABLE)) ? 1'b1:1'b0;  // logic for wr_enb
	 assign rd_enb = ((~pwrite) && (present==ENABLE)) ? 1'b1:1'b0;  // logic for rd_enb

//-----------------------End of SPI FSM---------------------------------//
///----------------------------------------------/-----------------------//	 


	 //to store data in registers of SPI
	 // logic for storing data in SPI_CR1 register
	 always@(posedge pclk or negedge presetn)
	 begin
		 if(!presetn)
			 SPI_CR1<=8'h04;
		 else
		 begin
			 if(wr_enb)
			 begin
				 if(paddr==3'b000)
					 SPI_CR1<= pw_data; //8'h3E;
				 else
					 SPI_CR1<=SPI_CR1;
			 end
			 //else
				// SPI_CR1<=8'h04;
		 end
	 end
	 
	 //logic for storing in the SPI_CR2 register
	 always@(posedge pclk or negedge presetn)
	 begin
		 if(!presetn)
			 SPI_CR2<=8'h00;
		 else
		 begin
			 if(wr_enb)
			 begin
				 if(paddr==3'b001)
				 begin
					 //CR2_mask<=8'b00011011;
					 SPI_CR2<= (pw_data & 8'b0001_1011);
				 end
				 else
					 SPI_CR2<=SPI_CR2;
			 end
			// else
				 //SPI_CR2<=8'h00;
		 end
	 end
	 //logic for storing in the baud rate register SPI_BR
	 always@(posedge pclk or negedge presetn)
	 begin
		 if(!presetn)
			 SPI_BR<=8'h00;
		 else
		 begin
			 if(wr_enb)
			 begin
				 if(paddr==3'b010)
				 begin
					// BR_mask <= 8'b01110111;
					 SPI_BR <= (pw_data & 8'b01110111);
				 end
				 else
					 SPI_BR<=SPI_BR;
			 end
			// else
			//	 SPI_BR<=8'h00;
		 end
	 end

	 //logic for the modf from SR using modf_en from CR2
	assign modf = ((~ss) & mstr & modf_en & (~ss_oe));

	//logic for the sptef from SR 
	assign sptef = (SPI_DR==8'h00) ? 1'b1:1'b0;

	//logic for spif from SR
	assign spif = (SPI_DR!=8'h00) ? 1'b1:1'b0;

	 //logic for storing in the status register SPI_SR
	 always@(*)
		begin
	       		if(!presetn)
				SPI_SR <= 8'b00100000;
			else
				SPI_SR <= {spif,1'b0,sptef,modf,4'b0};
		end
		
	// assign SPI_SR = (presetn) ? 8'b00100000 : {spif,1'b0,sptef,modf,4'b0};

	 //logic for the SPI data register SPI_DR
	 always@(posedge pclk or negedge presetn)
	 begin
		if(!presetn)
			SPI_DR<=8'h00;
		else
		begin
			if(wr_enb)
			begin
				if(paddr==3'b101)
				begin
					SPI_DR<=pw_data;
				end
				else
					SPI_DR<=SPI_DR;
			end
			else
			begin
				if (!((SPI_DR==pw_data) && (SPI_DR!=data_miso) && ((spi_mode==spi_run) || (spi_mode==spi_wait))))
				begin
					if(receive_data && ((spi_mode==2'b00) || (spi_mode==2'b01)))
					begin
						SPI_DR<=data_miso;
					end
					else
						SPI_DR<=SPI_DR;
				end
				//else
					//SPI_DR<=8'b0;

			end
		end
	end
//-----------------------End of SPI registers---------------------------------//
///----------------------------------------------/-----------------------//

	//logic for the send_data - to tx data from SPI to peripherals
	always@(posedge pclk or negedge presetn)
	begin
		if(!presetn)
			send_data<=1'b0;
		else
		begin
			if(wr_enb)
				send_data<=1'b0;
			else
			begin
				if((SPI_DR==pw_data) && (SPI_DR!=data_miso) && ((spi_mode==spi_run) || (spi_mode==spi_wait)))
					send_data<=1'b1;
				else
					send_data<=1'b0;
			end
		end
	end
	//logic for the data_mosi
	always@(posedge pclk or negedge presetn)
	begin
		if(!presetn)
			data_mosi<=8'b0;
		else
		begin
			if((SPI_DR==pw_data) && (SPI_DR!=data_miso) && ((spi_mode==spi_run) || (spi_mode==spi_wait)))
				data_mosi<=SPI_DR;
			else
				data_mosi<=data_mosi;
		end
	end
	
	//logic for the SPI_interrupt_request 
	always@(*)
	begin
		if((~spie) && (~sptie))
			spi_interrupt_request=1'b0;
		else
		begin
			if((~sptie) && (spie))
				spi_interrupt_request = (spif | modf);
			else
			begin
				if((~spie) && (sptie))
					spi_interrupt_request=sptef;
				else
					spi_interrupt_request = (spif | modf | sptef);
			end
		end
	end

	//logic for the pr_data which reads data from SPI_DR
	always@(*)
	begin
		if(rd_enb)
		begin
			case(paddr)
				3'd0: pr_data=SPI_CR1;
				3'd1: pr_data=SPI_CR2;
				3'd2: pr_data=SPI_BR;
				3'd3: pr_data=SPI_SR;
				3'd5: pr_data=SPI_DR;
				default: pr_data=0;
			endcase
		end
		else
			pr_data=8'b0;
	end
	endmodule*/
	



	
	



	                                              
					
		      	
	 

	 




	 




	
		

