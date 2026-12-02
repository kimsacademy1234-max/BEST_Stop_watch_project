
`timescale 1ns / 1ps


module tb_simple_cpu();


	logic clk = 0;
	logic rst = 1;
	logic [31:0] out;


simple_cpu CPU(.*);

always #5 clk = ~clk;



	initial begin
		$fsdbDumpfile("novas.fsdb");
		$fsdbDumpvars(0,tb_simple_cpu,"+mda");
	end


	initial begin
		
		#10;
		rst = 0;
		#500;
		$display("out =%4d", out);
		$finish;
	
	end

endmodule
