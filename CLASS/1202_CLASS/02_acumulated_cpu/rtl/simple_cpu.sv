`timescale 1ns / 1ps


module simple_cpu(
	input logic clk,
	input logic rst,
	output logic [31:0]  out
	

);


logic asrc_sel;
logic aload;
logic out_sel;
logic lt10;
logic sumsrc_sel;
logic alu_sel;
logic sumload;


data_path DATA_PATH(

	.asrc_sel (asrc_sel),
	.aload    (aload),
	.out_sel  (out_sel),
	.*
);

control_unit CONTROL_UNIT(


	.asrc_sel (asrc_sel),
	.aload    (aload),   
	.out_sel  (out_sel), 
	.*


);




endmodule





module control_unit(

	
	input  logic clk,
	input  logic rst,
	input  logic lt10,
	output logic asrc_sel,
	output logic sumsrc_sel,
	output logic alu_sel,
	output logic sumload,
	output logic aload,
	output logic out_sel
	

);



typedef enum logic [2:0] {
LOAD = 3'd0,
BRANCH = 3'd1,
STORE_A = 3'd2,
STORE_SUM = 3'd3,
OUT = 3'd4
} state_e;

state_e c_state, n_state;


logic [3:0] cnt,n_cnt; 

always_ff@(posedge clk,posedge rst)begin

	if(rst) begin c_state <= LOAD; cnt <= 0; 
			end
	else begin c_state <= n_state; cnt <= n_cnt; 
	end
	

end

always_comb begin
	
		n_state = c_state ;
		n_cnt = cnt;
		case(c_state)
		
		LOAD : n_state = BRANCH;
		BRANCH : if(lt10)begin
				n_state = STORE_A;
		     end
			 else begin
				n_state = OUT;
			 end
		STORE_A : n_state = STORE_SUM;
		STORE_SUM : n_state = BRANCH;
		OUT : n_state = OUT;
		
	

		endcase

end

assign out_sel    = (c_state == OUT) ? '1 : '0;
assign aload      = (c_state == LOAD || c_state == STORE_A ) ? '1 : '0;
assign asrc_sel   = (c_state == STORE_A) ? '1 : '0;
assign sumsrc_sel =	(c_state == STORE_SUM) ? '1 : '0; 
assign sumload    = (c_state == LOAD || c_state == STORE_SUM) ? '1 : '0; 
assign alu_sel    = (c_state == STORE_SUM) ? '1 : '0; 

endmodule


//===================================================================================
module data_path(

	input logic asrc_sel,
	input logic sumsrc_sel,
	input logic alu_sel,

	input logic aload,
	input logic sumload,
	input logic out_sel,

	input logic clk,
	input logic rst,
	output logic lt10,
	output logic [31:0] out
);


logic [31:0] reg_a_in; 
logic [31:0] reg_a_out; 
logic [31:0] sum_in;
logic [31:0] sum_out;

logic [31:0] alu_result;

logic [31:0] alu_1;


reg_a U_A_REG(


.d (reg_a_in),
.q (reg_a_out),
.load(aload),
.*

);

mux2x1 LOAD_A_MUX(
	.sel     (asrc_sel),
	.mux_0    ('0),
	.mux_1    (alu_result),
	.mux_out (reg_a_in)
);

reg_a U_SUM_REG(

.d (sum_in),
.q (sum_out),
.load(sumload),
.*

);


alu ALU(

	.alu_0      (reg_a_out),
	.alu_1      (alu_1),
	.alu_result (alu_result)


);

mux2x1 SUM_MUX_ALU1(
	.sel     (alu_sel),
	.mux_0    (32'd1),
	.mux_1    (sum_out),
	.mux_out (alu_1)
);

mux2x1 LOAD_SUM_MUX(
	.sel     (sumsrc_sel),
	.mux_0    ('0),
	.mux_1    (alu_result),
	.mux_out (sum_in)
);


lt10_comp LT10(
	.comp_a(reg_a_out),
	.comp_b(32'd10),
	.lt(lt10)


);


assign out = out_sel ? sum_out : 'z; 



endmodule





module reg_a(

	input logic clk, 
	input logic rst,
	input logic load,
	input logic [31:0] d,
	output logic [31:0] q

);


always_ff@(posedge clk or posedge rst)begin

	if(rst) q <= 0;
	else begin
		
		if(load)begin
			q<= d; 
			
		end
	

	end

end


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



