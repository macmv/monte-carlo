set_property ALLOW_COMBINATORIAL_LOOPS TRUE [get_nets -hier -filter {NAME =~ *u_trng/g_ro*/n*}]

set_disable_timing -from I0 -to O [get_cells -hier -filter {NAME =~ *u_trng/g_ro*/u_nand}]

set_false_path -to [get_cells -hier -filter {NAME =~ *u_trng/s1_reg*}]

create_pblock pb_trng
add_cells_to_pblock pb_trng [get_cells -hier -filter {NAME =~ *u_trng/g_ro*}]
add_cells_to_pblock pb_trng [get_cells -hier -filter {NAME =~ *u_trng/s1_reg*}]
add_cells_to_pblock pb_trng [get_cells -hier -filter {NAME =~ *u_trng/s2_reg*}]
resize_pblock pb_trng -add {SLICE_X0Y0:SLICE_X11Y24}
set_property EXCLUDE_PLACEMENT TRUE [get_pblocks pb_trng]
