#! /bin/bash

set -eux pipefail

mkdir -p out

iverilog -g2012 -o out/mc_pi_tb sim/mc_pi_test.v hdl/mc_pi.v
vvp out/mc_pi_tb

iverilog -g2012 -o out/lfsr_tb sim/lfsr_test.v hdl/lfsr.v
vvp out/lfsr_tb

# iverilog -g2012 -DRO_SIM_MODEL -o sim/mc_pi_tb sim/mc_pi_test.v hdl/mc_pi.v
# vvp sim/mc_pi_tb
