`timescale 1ns / 1ps

//==========================================================================
// RV32I_TOP
//
//   INSTRUCTION_MEM <-- pc / instr --> RV32I_CPU
//                                         |
//                     ADDR/wreq/transfer/write_en  |  PRDATA/PREADY
//                                         v
//                                   APB_REQUESTER
//                                         |  PSELx[0] / PENABLE / PWRITE / PADDR / PWDATA
//                                         v
//                                      APB_RAM   (PSEL0, slave 0 : 0x1000_0xxx)
//
//   slave 1~5 (GPO / GPI / GPIO / FND / UART) 는 아직 없으므로 PRDATA = 0, PREADY = 0 으로 묶어둠
//==========================================================================
module RV32I_TOP
	import rv32i_pkg::*;
(
	input  logic       clk,
	input  logic       rst,
	input  logic [7:0] gpi,
	output wire  [7:0] gpo // active-low (CPU PRESET_n / APB PRESETn)
);


//--------------------------------------------------------------------------
// CPU <-> INSTRUCTION_MEM
//--------------------------------------------------------------------------
logic [31:0]      instr;
logic [31:0]      pc;
logic rst_n;

assign rst_n = !rst;
//--------------------------------------------------------------------------
// CPU <-> APB_REQUESTER
//--------------------------------------------------------------------------
logic [31:0]      cpu_addr;      // CPU PADDR  -> REQUESTER ADDR
logic [31:0]      cpu_wdata;     // CPU wdata  -> REQUESTER wreq (32bit write data)
logic             cpu_transfer;  // CPU transfer -> REQUESTER transfer
logic             cpu_write;     // CPU wreq     -> REQUESTER write_en (store 일 때 1)
logic [31:0]      cpu_rdata;     // REQUESTER PRDATA -> CPU PRDATA
logic             cpu_ready;     // REQUESTER PREADY -> CPU PREADY
s_il_type_func3_t mem_control;   // CPU -> APB_RAM (byte/half/word, sign 제어)

//--------------------------------------------------------------------------
// APB bus (REQUESTER <-> slaves)
//--------------------------------------------------------------------------
logic [5:0]       PSELx;
logic             PENABLE;
logic             PWRITE;
logic [31:0]      PADDR;
logic [31:0]      PWDATA;

logic [5:0]       PREADY_SLAVE;
logic [31:0]      PRDATA0, PRDATA1, PRDATA2, PRDATA3, PRDATA4, PRDATA5;
logic             PREADY0,PREADY1,PREADY2;


// slave PREADY 묶음 (bit 위치 = PSELx 위치)
assign PREADY_SLAVE = {3'b0,PREADY2,PREADY1, PREADY0};

// 미구현 slave
assign PRDATA3 = '0;
assign PRDATA4 = '0;
assign PRDATA5 = '0;



//==========================================================================
// GPI 
//==========================================================================

GPI U_GPI(
	.gpi      (gpi),
	.PCLK     (clk),
	.PRESET_n (rst_n),
	.PENABLE  (PENABLE),
	.PWRITE   (PWRITE),
	.PWDATA   (PWDATA),
	.PADDR    (PADDR),
	.PSEL2    (PSELx[2]),
	.PREADY   (PREADY2),
	.PRDATA2  (PRDATA2)
);


GPO U_GPO(
	.PCLK     (clk),
	.PRESET_n (rst_n),
	.PENABLE  (PENABLE),
	.PWRITE   (PWRITE),
	.PWDATA   (PWDATA),
	.PADDR    (PADDR),
	.PSEL1    (PSELx[1]),
	.PREADY   (PREADY1),
	.PRDATA1  (PRDATA1),
	.gpo      (gpo)
);





//==========================================================================
// CPU
//==========================================================================
RV32I_CPU U_RV32I_CPU (
	.PCLK        (clk),
	.PRESET_n    (rst_n),
	.instr       (instr),
	.PRDATA      (cpu_rdata),
	.PREADY      (cpu_ready),
	.transfer    (cpu_transfer),
	.pc          (pc),
	.PADDR       (cpu_addr),
	.wdata       (cpu_wdata),
	.mem_control (mem_control),
	.wreq        (cpu_write)
);


//==========================================================================
// INSTRUCTION MEMORY
//==========================================================================
INSTRUCTION_MEM U_INSTRUCTION_MEM (
	.instr_addr (pc),
	.instr      (instr)
);


//==========================================================================
// APB REQUESTER (master)
//==========================================================================
APB_REQUESTER U_APB_REQUESTER (
	.PCLK         (clk),
	.PRESETn      (rst_n),

	// APB side
	.PREADY_SLAVE (PREADY_SLAVE),
	.PRDATA0      (PRDATA0),
	.PRDATA1      (PRDATA1),
	.PRDATA2      (PRDATA2),
	.PRDATA3      (PRDATA3),
	.PRDATA4      (PRDATA4),
	.PRDATA5      (PRDATA5),
	.PSELx        (PSELx),
	.PENABLE      (PENABLE),
	.PWRITE       (PWRITE),
	.PWDATA       (PWDATA),
	.PADDR        (PADDR),

	// CPU side
	.PRDATA       (cpu_rdata),
	.PREADY       (cpu_ready),
	.ADDR         (cpu_addr),
	.wreq         (cpu_wdata),
	.transfer     (cpu_transfer),
	.write_en     (cpu_write)
);


//==========================================================================
// APB SLAVE 0 : RAM
//==========================================================================
APB_RAM U_APB_RAM (
	.mem_control (mem_control),
	.PCLK        (clk),
	.PENABLE     (PENABLE),
	.PWRITE      (PWRITE),
	.PWDATA      (PWDATA),
	.PADDR       (PADDR),
	.PSEL0       (PSELx[0]),
	.PREADY      (PREADY0),
	.PRDATA0     (PRDATA0)
);



endmodule
