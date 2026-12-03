#! /bin/bash

set -eux pipefail

mkdir -p out

# iverilog -g2012 -o out/mc_pi_tb sim/mc_pi_test.v hdl/mc_pi.v
# vvp out/mc_pi_tb
# 
# iverilog -g2012 -o out/lfsr_tb sim/lfsr_test.v hdl/lfsr.v
# vvp out/lfsr_tb
# 
# iverilog -g2012 -o out/lfsr_stats sim/lfsr_stats.v hdl/lfsr.v
# vvp out/lfsr_stats > out/lfsr.out
# 
# iverilog -g2012 -DRO_SIM_MODEL -o out/rng_stats sim/rng_stats.v hdl/rng.v hdl/ro_trng.v hdl/lfsr.v
# vvp out/rng_stats > out/rng.out

# iverilog -g2012 -DRO_SIM_MODEL -o sim/mc_pi_tb sim/mc_pi_test.v hdl/mc_pi.v
# vvp sim/mc_pi_tb

iverilog -g2012 -o out/pi_cdc sim/tb_pi_cdc.v hdl/pi_cdc.v
vvp out/pi_cdc > out/pi_cdc.out
