set_clock_groups -asynchronous \
  -group [get_clocks -include_generated_clocks clk] \
  -group [get_clocks clk_fpga_0]
