# run_quartus.tcl - compile ram_sp in Quartus Prime Lite and print the memory usage.
# Usage (from this folder):   quartus_sh -t run_quartus.tcl
# Default device: Cyclone V 5CEBA4F23C7 (DE0-CV class, free in Lite). Change DEVICE below.
set DEVICE "5CEBA4F23C7"
set FAMILY "Cyclone V"
project_new ram_sp_demo -overwrite
set_global_assignment -name FAMILY $FAMILY
set_global_assignment -name DEVICE $DEVICE
set_global_assignment -name TOP_LEVEL_ENTITY ram_sp
set_global_assignment -name VERILOG_FILE rtl/ram_sp.v
set_global_assignment -name VERILOG_FILE rtl/ram_sdp.v
# keep the RAM ports from being optimised away when ram_sp is the top level
set_global_assignment -name VIRTUAL_PIN ON -to *
load_package flow
execute_flow -compile
project_close
puts "Done. Open output_files/ram_sp_demo.fit.summary -> 'Total block memory bits' and 'Total RAM Blocks'."
