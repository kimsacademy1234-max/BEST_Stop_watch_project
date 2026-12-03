# 파형에 신호 자동 추가: top 바로 아래 이름에 dut 가 들어간 인스턴스(DUT, u_dut 등)만 넣음
# DUT 인스턴스가 없으면 top 신호 + 바로 아래 scope(interface 등)마다 구분선 + 신호
# (log_wave -recursive * 로 전부 기록하므로 다른 신호는 Scope 창에서 끌어다 넣으면 됨)
proc xsv_add_waves {} {
  set duts {}
  foreach s [get_scopes /tb_RV32I_TOP/*] {
    if {[regexp -nocase {dut} [file tail $s]]} { lappend duts $s }
  }
  if {[llength $duts] > 0} {
    foreach s $duts {
      if {[llength $duts] > 1} { add_wave_divider [file tail $s] }
      catch {add_wave $s}
    }
    return
  }
  catch {add_wave /tb_RV32I_TOP}
  foreach s [get_scopes /tb_RV32I_TOP/*] {
    if {[llength [get_objects $s/*]] == 0} continue
    add_wave_divider [file tail $s]
    catch {add_wave $s}
  }
}
proc rl {} {
  set bin {C:/Xilinx/Vivado/2020.2/bin}
  catch {save_wave_config xsv.wcfg}
  catch {close_sim -force}
  puts "rl: compile"
  if {[catch {exec -ignorestderr $bin/xvlog.bat -sv -L uvm {D:/26_AI_CAMP_2/System_Verilog/system_verilog/cpu_project/sim/tb_RV32I_TOP.sv} {D:/26_AI_CAMP_2/System_Verilog/system_verilog/cpu_project/rtl/rv32i_pkg.sv} {D:/26_AI_CAMP_2/System_Verilog/system_verilog/cpu_project/rtl/RV32I_TOP.sv} {D:/26_AI_CAMP_2/System_Verilog/system_verilog/cpu_project/rtl/RV32I_CPU.sv} {D:/26_AI_CAMP_2/System_Verilog/system_verilog/cpu_project/rtl/INSTRUCTION_MEM.sv}} m]} { puts $m; puts "rl: compile FAIL (xvlog.log)"; return }
  puts "rl: elaborate"
  if {[catch {exec -ignorestderr $bin/xelab.bat tb_RV32I_TOP -L uvm -timescale 1ns/1ps -s sim -debug typical} m]} { puts $m; puts "rl: elaborate FAIL (elaborate.log)"; return }
  xsim sim
  if {![file exists xsv.wcfg] || [catch {open_wave_config xsv.wcfg}]} { xsv_add_waves }
  log_wave -recursive *
  run all
  puts "rl: done"
}
file delete -force xsv.wcfg
log_wave -recursive *
xsv_add_waves
run all
puts "xsv: edit TB, then type 'rl' here to reload"
