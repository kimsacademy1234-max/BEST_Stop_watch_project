`timescale 1ns / 1ps


module INSTRUCTION_MEM
	import rv32i_pkg::*;
(
	

	input  logic [31:0] instr_addr,
	output logic [31:0] instr
	

);



inst_t inst_rom [0:63];


		// add rd rs1 rs2 
	initial begin
		// S_type for문용 변수 (initial 블록 맨 앞에 선언해야 함)
		s_type_func3_t st_func3;   // SW / SH / SB
		logic   [11:0] st_addr;    // 저장 주소 = x0 + imm = imm
		int            st_size;    // 저장 크기 (byte)

		inst_rom[0].r = '{func7: 7'b000_0000,
					   rs2 : 5'd1,
					   rs1 : 5'd31,
					   func3 : 3'b000,
					   rd : 5'd28,
					   opcode : R_type
							};
		// add x28 x31 x1 

		inst_rom[1].r = '{func7: 7'b000_0000,
					   rs2    : 5'd1,
					   rs1    : 5'd31,
					   func3  : 3'b000,
					   rd     : 5'd28,
					   opcode : R_type
							};
		// add x28 x30 x1 



		
		inst_rom[2].r = '{func7: 7'b010_0000,
					   rs2 : 5'd1,
					   rs1 : 5'd0,
					   func3 : 3'b000,
					   rd : 5'd27,
					   opcode : R_type
							};
		// sub x27 x0 x1 



		inst_rom[3].r = '{func7: 7'b000_0000,
					   rs2 : 5'd2,
					   rs1 : 5'd2,
					   func3 : 3'b100,
					   rd : 5'd9,
					   opcode : R_type
							};

		inst_rom[4].r = '{func7: 7'b000_0000,
					   rs2 : 5'd5,
					   rs1 : 5'd5,
					   func3 : 3'd6,
					   rd : 5'd9,
					   opcode : R_type
							};
	
		// OR x9 x10 x5


		inst_rom[5].r = '{func7: 7'b000_0000,
					   rs2 : 5'd5,
					   rs1 : 5'd10,
					   func3 : 3'd7,
					   rd : 5'd9,
					   opcode : R_type
							};

		// and x9 x10 x5 


		inst_rom[5].r = '{func7: 7'b000_0000,
					   rs2 : 5'd5,
					   rs1 : 5'd11,
					   func3 : 3'd1,
					   rd : 5'd11,
					   opcode : R_type
							};

		// 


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

		inst_rom[10].s = '{
					imm_11_5 : 7'd0,
		 			rs2      : x15,
		 			rs1      : x0,
		 			func3    : SW, 
					imm_4_0  : 5'd28,
					opcode   : S_type
					};
		// S_type : 해석) 데이터 메모리의 주소 offset(rs1 = 0) + 28 에 x15 데이터 word 사이즈로 저장한다


		inst_rom[11].s = '{
					imm_11_5 : 7'd0,
		 			rs2      : x25,
		 			rs1      : x0,
		 			func3    : SH, 
					imm_4_0  : 5'd28,
					opcode   : S_type
					};
					
		inst_rom[12].s = '{
					imm_11_5 : 7'd0,
		 			rs2      : x10,
		 			rs1      : x0,
		 			func3    : SB,
					imm_4_0  : 5'd15,
					opcode   : S_type
					};

		// SW x3 -> SH x3 -> SB x3 순서로 inst_rom[13] ~ inst_rom[21] 채움
		// 주소를 저장 크기만큼 증가 -> natural aligned + 겹침 없음
		//   SW : 32, 36, 40   (4의 배수)
		//   SH : 44, 46, 48   (2의 배수)
		//   SB : 50, 51, 52
		// base 32 : 위 inst_rom[10~12] 이 쓰는 주소(15, 28~31)와 안 겹치게
		st_addr = 12'd32;

		for (int t = 0; t < 3; t++) begin          // t = 0:SW, 1:SH, 2:SB
			for (int k = 0; k < 3; k++) begin      // 종류별 3개씩

				case (t)
					0       : begin st_func3 = SW; st_size = 4; end
					1       : begin st_func3 = SH; st_size = 2; end
					default : begin st_func3 = SB; st_size = 1; end
				endcase

				inst_rom[13 + t*3 + k].s = '{
					imm_11_5 : st_addr[11:5],
					rs2      : 5'(t*3 + k + 1),    // x1 ~ x9 값을 저장
					rs1      : x0,
					func3    : st_func3,
					imm_4_0  : st_addr[4:0],
					opcode   : S_type
					};

				st_addr = st_addr + st_size;
			end
		end

	end



assign instr = inst_rom[instr_addr[31:2]];
// pc가 4씩 증가하므로 -> word align 으로 접근 가능하다 나누기 4니깐 




endmodule
