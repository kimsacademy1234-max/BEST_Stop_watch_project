`timescale 1ns / 1ps

import rv32i_pkg::*;

module RV32I_CPU(
	input logic clk,
	input logic rst,
	input [31:0] instr,
	output [31:0] pc,

	output logic [31:0] daddr,
	output logic [31:0] dwdata,
	output logic [2:0]  itype, // for data memory : SB,SH,SW,LB,LH
	output logic        dwe
	

);


logic write_en;
logic alu_src;
alu_op_t alu_control;

control_unit U_CONTROL(

	.opcode(opcode_type_t'(instr[6:0])),
	.func3(instr[14:12]),
	.func7(instr[31:25]),
	.*



);

data_path U_DATA_PATH(

	.RA1 (register_type_t'(instr[19:15])),
    .RA2 (register_type_t'(instr[24:20])),
    .WA  (register_type_t'(instr[11:7])),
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
	output alu_op_t alu_control,
	
	output logic alu_src,
	output logic [2:0] itype, // for data memory : SB,SH,SW,LB,LH
	output logic dwe
	

);


always_comb begin
	write_en    = 0;
	alu_control = IDLE;
	alu_src     = 0;
	itype       = 0;
	dwe         = 0;
	case(opcode)
		R_type: begin
			alu_control = alu_op_t'({func3,func7[5]});
			write_en    = '1;
			alu_src     = '0;
			itype       = '0;
			dwe         = '0;
		end
		S_type : begin
			alu_control = ADD;
			write_en    = '0;
			alu_src     = '1;
			itype       = func3;
			dwe         = '1;

		end
		//B_type 
		//I_type 
		//IL_type		

	endcase
	
end



endmodule




//===================================================================================
module data_path#(
	parameter MEM_WIDTH = 32 
)(

	input logic [31:0] instr,
	input logic alu_src,
	input logic write_en,
	input logic clk,rst,

	input alu_op_t  alu_control,
	input register_type_t RA1,
	input register_type_t RA2,
	input register_type_t WA,

	output logic [MEM_WIDTH-1 : 0] pc,
	
	output logic [31:0] daddr,
	output logic [31:0] dwdata
);




logic [31:0] RD1, RD2;
logic [31:0] WD;
logic [31:0] imm_extend;
logic [31:0] alusrc_mux;


assign daddr = WD;
assign dwdata = RD2;



program_counter U_PC_COUNT(
	.*
);

imm_extends U_IMM_EXTEND(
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
	.alu_1      (alusrc_mux),
	.alu_result (WD)

);

mux2x1 MUX(
	
	.sel     (alu_src),
	.mux_0   (RD2),
	.mux_1   (imm_extend),
	.mux_out (alusrc_mux)

);



endmodule





module imm_extends (

	input  logic [31:0] instr,
	output logic [31:0] imm_extend
	
);

opcode_type_t opcode;

assign opcode = opcode_type_t'(instr[5:0]);


always_comb begin
	
	imm_extend = 32'd0;
		case(opcode)

		S_type : begin
			imm_extend = {{20{instr[31]}},instr[31:25],instr[11:7]};
		
		end
	
		endcase 



end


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
	input register_type_t RA1,
	input register_type_t RA2,
	input register_type_t WA,
	input logic [31:0] WD, 
	output logic [31:0] RD1,
	output logic [31:0] RD2

);

logic [31:0] register [0:MEM_WIDTH-1];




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



