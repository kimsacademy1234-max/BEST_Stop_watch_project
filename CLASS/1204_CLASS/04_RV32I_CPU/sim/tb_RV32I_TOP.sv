`timescale 1ns / 1ps


module tb_RV32I_TOP();
	import rv32i_pkg::*;

logic clk = 0;
logic rst = 1;


RV32I_TOP DUT(
	.*
);


always #5 clk = ~clk;


initial begin
	$fsdbDumpfile("novas.fsdb");
	$fsdbDumpvars(0,tb_RV32I_TOP,"+all");
end


//==========================================================================
// 레지스터 초기값 (경계값) : 여기만 고치면 됨
//   - 지정 안 한 레지스터는 x[i] = i 로 채움 (X 전파 방지)
//==========================================================================
logic [31:0] init_reg [0:31];

initial begin
	for (int i = 0; i < 32; i++) init_reg[i] = i;

	init_reg[0]  = 32'h0000_0000;   // x0 (hardwired 0)
	init_reg[1]  = 32'h0000_0001;   // +1
	init_reg[2]  = 32'h0000_0002;   // shift amount 2
	init_reg[4]  = 32'h8000_0000;   // SRL 대상 (MSB=1 -> 0 채움 확인)
	init_reg[5]  = 32'h0000_0020;   // 32 -> shamt[4:0]=0 경계
	init_reg[8]  = 32'h8000_0000;   // SRA 대상 (MSB=1 -> 부호 확장 확인)
	init_reg[10] = 32'hAAAA_AAAA;   // 비트 패턴
	init_reg[11] = 32'h8000_0001;   // SLL by 32(=0) -> 변화 없어야 함
	init_reg[14] = 32'h0000_0001;   // SLT/SLTU rs2 = 1
	init_reg[15] = 32'hFFFF_FFFF;   // SLT: -1 < 1 = 1 / SLTU: max < 1 = 0
	init_reg[29] = 32'h8000_0000;   // INT_MIN
	init_reg[30] = 32'h7FFF_FFFF;   // INT_MAX
	init_reg[31] = 32'hFFFF_FFFF;   // -1 / UINT_MAX
end


//==========================================================================
// Reference model
//==========================================================================
logic [31:0] ref_reg [0:31];

function automatic logic [31:0] ref_alu(
	input logic [2:0]  f3,
	input logic [6:0]  f7,
	input logic [31:0] a,
	input logic [31:0] b
);
	case (f3)
		3'b000 : return f7[5] ? (a - b) : (a + b);                 // ADD / SUB
		3'b001 : return a << b[4:0];                               // SLL
		3'b010 : return ($signed(a) < $signed(b)) ? 32'd1 : 32'd0; // SLT
		3'b011 : return (a < b) ? 32'd1 : 32'd0;                   // SLTU
		3'b100 : return a ^ b;                                     // XOR
		3'b101 : return f7[5] ? 32'($signed(a) >>> b[4:0])         // SRA
		                      : (a >> b[4:0]);                      // SRL
		3'b110 : return a | b;                                     // OR
		3'b111 : return a & b;                                     // AND
	endcase
endfunction


function automatic string disasm(inst_t ir);
	alu_op_t op;
	string   name;
	op   = alu_op_t'({ir.r.func3, ir.r.func7});
	name = op.name();
	if (name == "") name = $sformatf("??(f3=%0d,f7=%0h)", ir.r.func3, ir.r.func7);
	return $sformatf("%-6s x%0d, x%0d, x%0d", name, ir.r.rd, ir.r.rs1, ir.r.rs2);
endfunction


task automatic dump_regs();
	$display("---------------------------- REGISTER FILE ----------------------------");
	for (int i = 0; i < 32; i += 4) begin
		$display("x%-2d: %h   x%-2d: %h   x%-2d: %h   x%-2d: %h",
			i  , DUT.RV32I_CPU.U_DATA_PATH.REGISTER_FILE.register[i],
			i+1, DUT.RV32I_CPU.U_DATA_PATH.REGISTER_FILE.register[i+1],
			i+2, DUT.RV32I_CPU.U_DATA_PATH.REGISTER_FILE.register[i+2],
			i+3, DUT.RV32I_CPU.U_DATA_PATH.REGISTER_FILE.register[i+3]);
	end
	$display("------------------------------------------------------------------------");
endtask


//==========================================================================
// Main
//==========================================================================
int pass_cnt = 0;
int fail_cnt = 0;
int skip_cnt = 0;

initial begin
	inst_t       ir;
	logic [31:0] pc_now, a, b, exp_val, got_val;
	string       asm_str;

	// reset 유지한 채로 레지스터 초기화 -> 같은 negedge 에서 reset 해제
	// (다음 posedge 에서 inst_rom[0] 이 정확히 한 번 실행됨)
	repeat (2) @(negedge clk);
	for (int i = 0; i < 32; i++) begin
		DUT.RV32I_CPU.U_DATA_PATH.REGISTER_FILE.register[i] = init_reg[i];
		ref_reg[i] = init_reg[i];
	end
	rst = 0;

	$display("========================================================================");
	$display(" PC        INSTR      ASM                     rs1        rs2        expect     got");
	$display("========================================================================");

	for (int cyc = 0; cyc < 64; cyc++) begin
		// --- negedge : 이번 사이클 명령어 캡처 & 기대값 계산 ---
		pc_now = DUT.pc;
		ir     = DUT.instr;

		if ($isunknown(ir)) begin
			$display("[%0t] PC=%h : ROM 비어있음 (X) -> 테스트 종료", $time, pc_now);
			break;
		end

		asm_str = disasm(ir);

		if (ir.r.opcode !== R_type) begin
			$display(" %h  %h  %-22s  (R-type 아님, skip)", pc_now, ir, asm_str);
			skip_cnt++;
			@(negedge clk);
			continue;
		end

		a       = ref_reg[ir.r.rs1];
		b       = ref_reg[ir.r.rs2];
		exp_val = ref_alu(ir.r.func3, ir.r.func7, a, b);

		// --- posedge 지나서 다음 negedge : write-back 결과 확인 ---
		@(negedge clk);

		if (ir.r.rd == 0) begin
			$display(" %h  %h  %-22s  %h   %h   (rd=x0, write 무시)", pc_now, ir, asm_str, a, b);
			skip_cnt++;
			continue;
		end

		got_val = DUT.RV32I_CPU.U_DATA_PATH.REGISTER_FILE.register[ir.r.rd];
		ref_reg[ir.r.rd] = exp_val;

		if (got_val === exp_val) begin
			$display(" %h  %h  %-22s  %h   %h   %h   %h  PASS", pc_now, ir, asm_str, a, b, exp_val, got_val);
			pass_cnt++;
		end
		else begin
			$display(" %h  %h  %-22s  %h   %h   %h   %h  <<< FAIL", pc_now, ir, asm_str, a, b, exp_val, got_val);
			fail_cnt++;
		end
	end

	$display("========================================================================");
	$display(" RESULT : PASS = %0d   FAIL = %0d   SKIP = %0d", pass_cnt, fail_cnt, skip_cnt);
	if (fail_cnt == 0) $display(" ***** ALL TESTS PASSED *****");
	else               $display(" ***** SOME TESTS FAILED *****");
	$display("========================================================================");

	dump_regs();

	$finish;
end


endmodule
