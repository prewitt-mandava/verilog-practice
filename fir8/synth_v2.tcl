read_verilog fir8_v2.v
read_xdc fir8.xdc
synth_design -top fir8_v2 -part xc7a35tcpg236-1 -mode out_of_context
report_utilization    -file util_synth_v2.rpt
opt_design
place_design
route_design
report_utilization    -file util_impl_v2.rpt
report_timing_summary -file timing_impl_v2.rpt