
`timescale 1ns / 1ps


module simple_cpu(
	input logic clk,
	input logic rst,
	output logic [31:0]  out
	

);


logic asrc_sel;
logic aload;
logic out_sel;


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

	output logic asrc_sel,
	output logic aload,
	output logic out_sel
	

);



typedef enum logic [2:0] {
S1 = 3'd0,
S2 = 3'd1,
S3 = 3'd2
} state_e;

state_e c_state, n_state;


logic [3:0] cnt,n_cnt; 

always_ff@(posedge clk,posedge rst)begin

	if(rst) begin c_state <= S1; cnt <= 0; 
			end
	else begin c_state <= n_state; cnt <= n_cnt; 
	end
	

end

always_comb begin
	
		n_state = c_state ;
		n_cnt = cnt;
		case(c_state)
		
		S1 : n_state = S2;
		S2 :begin 
				if(n_cnt < 9 ) begin
					n_cnt = cnt + 1; 
					n_state = S2;
				end
				else begin
					n_cnt = 0;
					n_state = S3;
				end
			
			end
		S3 : n_state = S1;
	

		endcase

end

assign out_sel = (c_state == S3) ? '1 : '0;
assign aload  = (c_state == S1 || c_state == S2 ) ? '1 : '0;
assign asrc_sel = (c_state == S2) ? '1 : '0;


endmodule


//===================================================================================
module data_path(

	input logic asrc_sel,
	input logic aload,
	input logic out_sel,
	input logic clk,
	input logic rst,
	output logic [31:0] out
);


logic [31:0] load_in; 
logic [31:0] alu_in;
logic [31:0] alu_result;



reg_a U_REG(


.d (load_in),
.q (alu_in),
.*

);

mux2x1 LOAD_MUX(
	.sel     (asrc_sel),
	.mux_0    ('0),
	.mux_1    (alu_result),
	.mux_out (load_in)
);

alu ALU(

	.alu_0      (alu_in),
	.alu_1      (32'd1),
	.alu_result (alu_result)


);




assign out = out_sel ? alu_in : 'z; 




endmodule





module reg_a(

	input logic clk, 
	input logic rst,
	input logic aload,
	input logic [31:0] d,
	output logic [31:0] q

);


always_ff@(posedge clk or posedge rst)begin

	if(rst) q <= 0;
	else begin
		
		if(aload)begin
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


module mux2x1(

	input logic sel,
	input logic [31:0] mux_0,
	input logic [31:0] mux_1,
	
	output logic [31:0] mux_out


);



assign mux_out =  sel ? mux_1 : mux_0; 



endmodule




