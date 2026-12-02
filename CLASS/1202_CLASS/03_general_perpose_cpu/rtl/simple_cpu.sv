`timescale 1ns / 1ps


module simple_cpu(
	input logic clk,
	input logic rst,
	output logic [31:0]  out
	

);


logic       load;
logic       out_sel;
logic       lt10;
logic       regsrc_sel;
logic [1:0] raddr_0;
logic [1:0] raddr_1;
logic [1:0] waddr;

data_path DATA_PATH(
	.*
);

control_unit CONTROL_UNIT(
	.*

);




endmodule




module control_unit(

	
	input  logic clk,
	input  logic rst,
	input  logic lt10,
	

	output logic regsrc_sel,
	output logic load,
	output logic out_sel,
	output logic [1:0] raddr_0,
	output logic [1:0] raddr_1,
	output logic [1:0] waddr

);



typedef enum logic [2:0] {
	IDLE 	= 3'd7,
	LOAD_A  = 3'd0,
	LOAD_S  = 3'd1,
	STORE_1 = 3'd2,
	BRANCH  = 3'd3,
	STORE_A = 3'd4,
	STORE_S = 3'd5,
	OUT 	= 3'd6
	} state_e;

state_e c_state, n_state;


logic [3:0] cnt,n_cnt; 

always_ff@(posedge clk,posedge rst)begin

	if(rst) begin c_state <= IDLE; cnt <= 0; 
			end
	else begin c_state <= n_state; cnt <= n_cnt; 
	end
	

end

always_comb begin
	
		n_state = c_state ;
		n_cnt = cnt;
		case(c_state)
	
			IDLE   : begin

					n_state = LOAD_A;
					raddr_0 = 0;
					raddr_1 = 0;
					waddr   = 0;

					end

			LOAD_A : begin 
				n_state = LOAD_S;
				raddr_0 = 0;
				raddr_1 = 0;
				waddr   = 2'd2;
			end
			LOAD_S :begin 
				n_state = STORE_1;
				raddr_0 = 0;
				raddr_1 = 0;
				waddr   = 2'd3;
			end
			STORE_1:begin 
				n_state = BRANCH;
				raddr_0 = 0;
				raddr_1 = 0;
				waddr   = 2'd1;
			end 
		
			BRANCH :begin
					raddr_0 = 2'd2;
					raddr_1 = 0;
					waddr   = 2'd0;
				if(lt10)begin
					n_state = STORE_A;
				end
				else begin
					n_state = OUT;
				end
			end
			STORE_A :begin 
				n_state = STORE_S;
				raddr_0 = 2'd2;
				raddr_1 = 2'd1;
				waddr   = 2'd2;
			end
			STORE_S :begin 
				n_state = BRANCH;
				raddr_0 = 2'd2;
				raddr_1 = 2'd3;
				waddr   = 2'd3;
			end
			OUT     :begin 
				n_state = OUT;
				raddr_0 = 0;
				raddr_1 = 3;
				waddr   = 0;
			end
		
	

		endcase

end


assign out_sel    = (c_state == OUT) ? '1 : '0;
assign load       = (c_state == BRANCH || c_state == OUT) ? '0 : '1;
assign regsrc_sel = (c_state == STORE_1 || c_state == BRANCH ||
						c_state == OUT ) ? '0 : '1;




endmodule


//===================================================================================
module data_path(

	input logic regsrc_sel,
	input logic load,
	input logic out_sel,
	input logic clk,
	
	input logic [1:0] raddr_0,
	input logic [1:0] raddr_1,
	input logic [1:0] waddr,


	output logic lt10,
	output logic [31:0] out
);



logic [31:0] alu_result;



logic [31:0] rdata_0, rdata_1;
logic [31:0] wdata;



register_file#(
	.MEM_WIDTH(4)
) REGISTER (
	.*
);




mux2x1 LOAD_A_MUX(
	.sel     (regsrc_sel),
	.mux_0    (32'd1),
	.mux_1    (alu_result),
	.mux_out (wdata)
);



alu ALU(

	.alu_0      (rdata_0),
	.alu_1      (rdata_1),
	.alu_result (alu_result)


);



lt10_comp LT10(
	.comp_a(rdata_0),
	.comp_b(32'd10),
	.lt(lt10)


);


assign out = out_sel ? rdata_1 : 'z; 



endmodule





module register_file#(
	parameter MEM_WIDTH = 4
)(

	input logic clk, 
	input logic load,
	input logic [1:0] raddr_0,
	input logic [1:0] raddr_1,
	input logic [1:0] waddr,
	input logic [31:0] wdata, 
	output logic [31:0] rdata_0,
	output logic [31:0] rdata_1

);

logic [31:0] register [0:MEM_WIDTH-1];





always_ff@(posedge clk)begin

	if(load)begin
		register[waddr] <= wdata;
		end


end


assign rdata_0 = (raddr_0 == 2'd0)? '0:register[raddr_0];
assign rdata_1 = (raddr_1 == 2'd0)? '0:register[raddr_1];





endmodule




module alu(


	input logic [31:0] alu_0,
	input logic [31:0] alu_1,
	output logic [31:0] alu_result


);



assign alu_result = alu_0 + alu_1 ;




endmodule

module lt10_comp(
	input logic [31:0] comp_a,
	input logic [31:0] comp_b,
	output logic lt


);
	assign lt = (comp_a < comp_b) ? 1 : 0;


endmodule


module mux2x1(

	input logic sel,
	input logic [31:0] mux_0,
	input logic [31:0] mux_1,
	
	output logic [31:0] mux_out


);



assign mux_out =  sel ? mux_1 : mux_0; 



endmodule



