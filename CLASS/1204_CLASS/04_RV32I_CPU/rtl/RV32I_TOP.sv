`timescale 1ns / 1ps


module RV32I_TOP(
	input logic clk,rst
);



logic [31:0] instr,pc;
logic [31:0] daddr;
logic [31:0] dwdata;
logic [2:0]  itype;// for data memory : SB,SH,SW,LB,LH
logic        dwe;


RV32I_CPU RV32I_CPU(

	.*

);

INSTRUCTION_MEM INSTRUCTION_MEM(
	.instr_addr(pc),
	.*
);


DATA_MEMORY U_DATA_MEMORY(
	.*
);





endmodule
