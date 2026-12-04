`timescale 1ns / 1ps


module DATA_MEMORY
	import rv32i_pkg::*;	
(
	input  logic                 clk,
	input  logic                 dwe,
	input  logic		  [2:0]  itype,
	input  logic          [31:0] daddr,
	input  logic          [31:0] dwdata
	//output logic          [31:0] drdata

);



logic [7:0] data_mem [0:255] ; //256byte;

s_type_func3_t s_func3;

assign s_func3 = s_type_func3_t'(itype);




always_ff@(posedge clk)begin

	if(dwe)begin
	
		case(itype)

			SB 	: begin
			 	data_mem[daddr]   = dwdata[7:0];
			end

			SH 	: begin
			 	data_mem[daddr]   = dwdata[7:0];
			 	data_mem[daddr+1] = dwdata[15:8];
				
			  end

			SW : begin

			 	data_mem[daddr]   = dwdata[7:0];
			 	data_mem[daddr+1] = dwdata[15:8];
			 	data_mem[daddr+2] = dwdata[23:16];
			 	data_mem[daddr+3] = dwdata[31:24];

			end


		endcase


	end


end



endmodule
