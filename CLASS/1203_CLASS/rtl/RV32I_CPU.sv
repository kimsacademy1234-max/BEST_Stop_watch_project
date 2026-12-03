`timescale 1ns / 1ps

import rv32i_pkg::*;

module RV32I_CPU(
	input logic clk,
	input logic rst,
	input [31:0] instr,
	output [31:0] pc
);


logic write_en;
alu_op_t alu_control;

control_unit U_CONTROL(

	.opcode(opcode_type_t'(instr[6:0])),
	.func3(instr[14:12]),
	.func7(instr[31:25]),
	.write_en(write_en),
	.*



);

data_path U_DATA_PATH(

	.RA1 (instr[19:15]),
    .RA2 (instr[24:20]),
    .WA  (instr[11:7]),
	.write_en(write_en),
	.*

);



endmodule




module control_unit
	import rv32i_pkg::*;
(

	
	input opcode_type_t opcode,
	input logic [2:0] func3,
	input logic [6:0] func7,
	


	output logic write_en,
	output alu_op_t alu_control
	

);


always_comb begin
	case(opcode)
		R_type: begin
			alu_control = alu_op_t'({func3,func7});
			write_en = '1;
		end
		default : begin alu_control = alu_op_t'(0);
				  		write_en = '0;
				  end

	endcase
	
end



endmodule




//===================================================================================
module data_path#(
	parameter MEM_WIDTH = 32 
)(

	input logic write_en,
	input logic clk,rst,

	input alu_op_t alu_control,
	input logic [$clog2(MEM_WIDTH)-1:0] RA1,
	input logic [$clog2(MEM_WIDTH)-1:0] RA2,
	input logic [$clog2(MEM_WIDTH)-1:0] WA,

	output logic [MEM_WIDTH-1 : 0] pc 
);




logic [31:0] RD1, RD2;
logic [31:0] WD;


program_counter U_PC_COUNT(
	.*
);



register_file#(
	.MEM_WIDTH(MEM_WIDTH)
) REGISTER_FILE (
	.*
);




alu ALU(
	.alu_control(alu_control),
	.alu_0      (RD1),
	.alu_1      (RD2),
	.alu_result (WD)

);


endmodule




module program_counter#(
	parameter MEM_WIDTH = 32
)(

	input logic clk,rst,
	output logic [MEM_WIDTH-1 : 0] pc


);


logic [31:0] pc_d;


pc_alu U_ALU_PC(

	.alu_0(pc),
	.alu_1(32'd4),
	.alu_result(pc_d)

);


pc_register U_PC_REG(
.pc_q(pc),
.*
);



endmodule


//==========================================================================
module pc_register(
	input logic clk,rst,
	input logic [31:0] pc_d,
	output logic [31:0] pc_q

);

always_ff@(posedge clk ,posedge rst)begin
	if(rst) pc_q <= '0;
	else	pc_q <= pc_d;
end

endmodule


module pc_alu(

	input logic [31:0] alu_0,
	input logic [31:0] alu_1,
	output logic [31:0] alu_result


);

assign alu_result = alu_0 + alu_1;


endmodule


//===================================================================================

module register_file#(
	parameter MEM_WIDTH = 4
)(

	input logic clk, 
	input logic write_en,
	input logic [$clog2(MEM_WIDTH)-1:0] RA1,
	input logic [$clog2(MEM_WIDTH)-1:0] RA2,
	input logic [$clog2(MEM_WIDTH)-1:0] WA,
	input logic [31:0] WD, 
	output logic [31:0] RD1,
	output logic [31:0] RD2

);

logic [31:0] register [0:MEM_WIDTH-1];


initial begin 
	for(int i=1; i<32; i++)begin
		register[i] = i;

	end

end



always@(posedge clk)begin

	if(write_en)begin
		register[WA] <= WD;
		end


end


assign RD1 = (RA1=='0) ? '0 : register[RA1];
assign RD2 = (RA2=='0) ? '0 : register[RA2];





endmodule




module alu
	import rv32i_pkg::*;
(

	input alu_op_t alu_control,
	input logic [31:0] alu_0,
	input logic [31:0] alu_1,
	output logic [31:0] alu_result


);



logic [4:0] shamt;
assign shamt = alu_1[4:0];



always_comb begin

	
	case(alu_control)
		// func3_func7
		ADD     : alu_result = alu_0 + alu_1;
		SUB     : alu_result = alu_0 - alu_1;
		XOR     : alu_result = alu_0 ^ alu_1;
		OR      : alu_result = alu_0 | alu_1;
		AND     : alu_result = alu_0 & alu_1;
		SLL     : alu_result = alu_0 << shamt;
		SRL     : alu_result = alu_0 >> shamt;
		SRA     : alu_result = $signed(alu_0) >>> shamt;
		SLT     : alu_result = ($signed(alu_0) < $signed(alu_1))? 32'd1 : 32'd0;
        SLT_U   : alu_result = (alu_0 < alu_1)? 32'd1 : 32'd0;
		default : alu_result = 'x;

	endcase	

end


endmodule




module mux2x1(

	input logic sel,
	input logic [31:0] mux_0,
	input logic [31:0] mux_1,
	
	output logic [31:0] mux_out


);



assign mux_out =  sel ? mux_1 : mux_0; 



endmodule



