`timescale 1ns / 1ps


module APB_RAM
	import rv32i_pkg::*;	
(


	input  s_il_type_func3_t mem_control,
	input  logic        PCLK,
	input  logic        PENABLE,
	input  logic        PWRITE,
	input  logic [31:0] PWDATA,
	input  logic [31:0] PADDR,
	input  logic        PSEL0,
	output logic        PREADY,
	output logic [31:0] PRDATA0


);

logic dwe;
logic [31:0] daddr;
logic [31:0] dwdata;


APB_COMPLETER U_APB_COMPLETER(
	.*
);


DATA_RAM U_DATA_RAM(
	.*
);



endmodule




module APB_COMPLETER(

	input logic        PENABLE,
	input logic        PWRITE,
	input logic [31:0] PWDATA,
	input logic [31:0] PADDR,
	input logic 	   PSEL0,
	


	output logic dwe,
	output logic [31:0] daddr,
	output logic [31:0] dwdata,
	output logic PREADY 

);

always_comb begin

	dwe    = 0;
	daddr  = 0;
	dwdata = 0;
	PREADY = 0;

	 if(PSEL0 && PENABLE)begin

		if(PWRITE)begin
			 dwe    = 1;
			 daddr  = 32'({PADDR[7:0]});
			 dwdata = PWDATA;
			 PREADY = 1;
		end
		
		else begin

			 dwe    = 0;
			 daddr  = 32'({PADDR[7:0]});
			 PREADY = 1;

		end



	 end

end

endmodule





module DATA_RAM
	import rv32i_pkg::*;	
(
	input  logic        PCLK,
	input  logic        dwe,
	
	input  s_il_type_func3_t mem_control,

	input  logic [31:0] daddr,
	input  logic [31:0] dwdata,
	output logic [31:0] PRDATA0

);



logic [7:0] data_mem [0:255] ; //256byte;




always_ff@(posedge PCLK)begin

	if(dwe)begin
		if(mem_control[5:3] == 3'b010)begin
			
			case(mem_control)

			SB 	: begin
			 	data_mem[daddr]   <= dwdata[7:0];
			end

			SH 	: begin
			 	data_mem[daddr]   <= dwdata[7:0];
			 	data_mem[daddr+1] <= dwdata[15:8];	
			  end

			SW : begin

			 	data_mem[daddr]   <= dwdata[7:0];
			 	data_mem[daddr+1] <= dwdata[15:8];
			 	data_mem[daddr+2] <= dwdata[23:16];
			 	data_mem[daddr+3] <= dwdata[31:24];
			end

			endcase
		end

	end

end


always_comb begin

			PRDATA0 = '0;   // latch 방지 
		if(mem_control[5:3] == 3'b000)begin

			case(mem_control)


				LB 	: begin
					PRDATA0 = 32'(signed'(data_mem[daddr]));
				end

				LH 	: begin
					PRDATA0 = 32'(signed'({data_mem[daddr+1],data_mem[daddr]}));
				end

				LW : begin
					PRDATA0 = 32'(signed'({data_mem[daddr+3],data_mem[daddr+2],data_mem[daddr+1],data_mem[daddr]}));
				end
				
				LBU : begin
					PRDATA0 = 32'(data_mem[daddr]);
				end

				LHU  : begin
					PRDATA0 = 32'({(data_mem[daddr+1]),(data_mem[daddr])});

				end


			endcase


		end

	end





endmodule
