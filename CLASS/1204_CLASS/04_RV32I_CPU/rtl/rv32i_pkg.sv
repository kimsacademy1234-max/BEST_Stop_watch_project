`timescale 1ns / 1ps


package rv32i_pkg;

typedef enum logic [6:0]{

	R_type  = 7'b011_0011,
	S_type  = 7'b010_0011,
	B_type  = 7'b110_0011,
	I_type  = 7'b001_0011,
	IL_type = 7'b000_0011


}opcode_type_t;


typedef enum logic [2:0]{
ADDI	= 3'd0, 	  
SLTI  	= 3'd2,
SLTIU	= 3'd3,
XORI  	= 3'd4,
ORI 	= 3'd6,
ANDI  	= 3'd7,
SLLI  	= 3'd1,
SRI  	= 3'd5

}i_type_fun3_t;


typedef enum logic [2:0]{
	SB = 3'd0,
	SH = 3'd1,
	SW = 3'd2

}s_type_func3_t;




typedef enum logic [4:0]{


	x0  = 5'd0,
	x1  = 5'd1,
	x2  = 5'd2,
	x3  = 5'd3,
	x4  = 5'd4,
	x5  = 5'd5,
	x6  = 5'd6,
	x7  = 5'd7,
	x8  = 5'd8,
	x9  = 5'd9,
	x10 = 5'd10,
	x11 = 5'd11,
	x12 = 5'd12,
	x13 = 5'd13,
	x14 = 5'd14,
	x15 = 5'd15,
	x16 = 5'd16,
	x17 = 5'd17,
	x18 = 5'd18,
	x19 = 5'd19,
	x20 = 5'd20,
	x21 = 5'd21,
	x22 = 5'd22,
	x23 = 5'd23,
	x24 = 5'd24,
	x25 = 5'd25,
	x26 = 5'd26,
	x27 = 5'd27,
	x28 = 5'd28,
	x29 = 5'd29,
	x30 = 5'd30,
	x31 = 5'd31


}register_type_t;








typedef struct packed {

	logic         [6:0] func7;
	logic         [4:0] rs2;
	logic         [4:0] rs1;
	logic         [2:0] func3;
	logic         [4:0] rd;
	opcode_type_t       opcode;

}r_type_t;


typedef struct packed {
	logic         [11:0] imm;
	logic         [4:0]  rs1;
	i_type_fun3_t        func3;
	logic         [4:0]  rd;
	opcode_type_t        opcode;
}i_type_t;


typedef struct packed {
	logic         [6:0] imm_11_5;
	logic         [4:0]  rs2;
	logic         [4:0]  rs1;
	logic         [2:0]  func3;
	logic         [4:0]  imm_4_0;
	opcode_type_t        opcode;
}s_type_t;


typedef struct packed {
	logic                imm_12;
	logic         [10:5] imm_10_5;
	logic         [4:0]  rs2;
	logic         [4:0]  rs1;
	logic         [2:0]  func3;
	logic         [4:1]  imm_4_1;
	logic                imm_11;
	opcode_type_t        opcode;
}b_type_t;






typedef union packed {
	r_type_t r;
	i_type_t i;
	s_type_t s;
	b_type_t b;
} inst_t; 

typedef enum logic [3:0] {

			// func3[2:0] /func7[5]
	ADD   = 4'b000_0,
	SUB   = 4'b000_1,
	XOR   = 4'b100_0,
	OR    = 4'b110_0,
	AND   = 4'b111_0,
	SLL   = 4'b001_0,
	SRL   = 4'b101_0,
	SRA   = 4'b101_1,
	SLT   = 4'b010_0,
	SLT_U = 4'b011_0,
	IDLE  = 'x
} alu_op_t;



endpackage
