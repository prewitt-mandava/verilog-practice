read_verilog fir8.v
read_xdc fir8.xdc
synth_design -top fir8 -part xc7a35tcpg236-1 -mode out_of_context
report_utilization    -file util_synth.rpt
opt_design
place_design
route_design
report_utilization    -file util_impl.rpt
report_timing_summary -file timing_impl.rpt