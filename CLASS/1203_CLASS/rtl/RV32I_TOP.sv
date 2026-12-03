`timescale 1ns / 1ps


module RV32I_TOP(
	input logic clk,rst
);



logic [31:0] instr,pc;

RV32I_CPU RV32I_CPU(

	.*

);

INSTRUCTION_MEM INSTRUCTION_MEM(
	.instr_addr(pc),
	.*
);




endmodule
