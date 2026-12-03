`timescale 1ns / 1ps


package rv32i_pkg;

typedef enum logic [6:0]{

R_type = 7'b011_0011


}opcode_type_t;





typedef struct packed {

logic [6:0] func7;
logic [4:0] rs2;
logic [4:0] rs1;
logic [2:0] func3;
logic [4:0] rd;
opcode_type_t opcode;

}r_type_t;



typedef union packed {
	r_type_t r;
} inst_t; 

typedef enum logic [9:0] {

	ADD   = 10'b000_000_0000,
	SUB   = 10'b000_010_0000,
	XOR   = 10'b100_000_0000,
	OR    = 10'b110_000_0000,
	AND   = 10'b111_000_0000,
	SLL   = 10'b001_000_0000,
	SRL   = 10'b101_000_0000,
	SRA   = 10'b101_010_0000,
	SLT   = 10'b010_000_0000,
	SLT_U = 10'b011_000_0000
} alu_op_t;



endpackage
