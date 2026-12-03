`timescale 1ns / 1ps


module INSTRUCTION_MEM
	import rv32i_pkg::*;
(
	

	input  logic [31:0] instr_addr,
	output logic [31:0] instr
	

);



inst_t inst_rom [0:15];

	initial begin
		
		inst_rom[0].r = '{func7: 7'b000_0000,
					   rs2 : 5'd6,
					   rs1 : 5'd5,
					   func3 : 3'b000,
					   rd : 5'd7,
					   opcode : R_type
							};

		
		inst_rom[1].r = '{func7: 7'b010_0000,
					   rs2 : 5'd6,
					   rs1 : 5'd5,
					   func3 : 3'b000,
					   rd : 5'd8,
					   opcode : R_type
							};

		
		inst_rom[2].r = '{func7: 7'b000_0000,
					   rs2 : 5'd2,
					   rs1 : 5'd2,
					   func3 : 3'b100,
					   rd : 5'd9,
					   opcode : R_type
							};

		inst_rom[3].r = '{func7: 7'b000_0000,
					   rs2 : 5'd5,
					   rs1 : 5'd10,
					   func3 : 3'd6,
					   rd : 5'd9,
					   opcode : R_type
							};
	
		// OR x9 x10 x5


		inst_rom[4].r = '{func7: 7'b000_0000,
					   rs2 : 5'd5,
					   rs1 : 5'd10,
					   func3 : 3'd7,
					   rd : 5'd9,
					   opcode : R_type
							};

		// and x9 x10 x5 


		inst_rom[5].r = '{func7: 7'b000_0000,
					   rs2 : 5'd2,
					   rs1 : 5'd11,
					   func3 : 3'd1,
					   rd : 5'd11,
					   opcode : R_type
							};

		// L_SHIFT x11 x11 x2  -> 11 곱하기 2^2


		inst_rom[6].r = '{func7: 7'b000_0000,
					   rs2 : 5'd2,
					   rs1 : 5'd4,
					   func3 : 3'd5,
					   rd : 5'd4,
					   opcode : R_type
							};
		// R_SHIFT x4 x4 x2   -> 4 나누기 2^2 


		inst_rom[7].r = '{func7: 7'b010_0000,
					   rs2 : 5'd2,
					   rs1 : 5'd8,
					   func3 : 3'd5,
					   rd : 5'd8,
					   opcode : R_type
							};
		
		//AR_SHIFT x8 x8 x2 


		inst_rom[8].r = '{func7: 7'b000_0000,
					   rs2 : 5'd14,
					   rs1 : 5'd15,
					   func3 : 3'd2,
					   rd : 5'd18,
					   opcode : R_type
							};
		// SLT x18 x15 x14    // rs1 < rs2 비교 참이면 1


		inst_rom[9].r = '{func7: 7'b000_0000,
					   rs2 : 5'd14,
					   rs1 : 5'd15,
					   func3 : 3'd3,
					   rd : 5'd18,
					   opcode : R_type
							};

		// SLT_U


	end
















assign instr = inst_rom[instr_addr[31:2]];
// pc가 4씩 증가하므로 -> word align 으로 접근 가능하다 나누기 4니깐 




endmodule
