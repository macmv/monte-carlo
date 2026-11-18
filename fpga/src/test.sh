#! /bin/bash

set -eux pipefail

iverilog -g2012 -o sim/mc_pi_tb sim/mc_pi_test.v hdl/mc_pi.v
vvp sim/mc_pi_tb

# iverilog -g2012 -DRO_SIM_MODEL -o sim/mc_pi_tb sim/mc_pi_test.v hdl/mc_pi.v
# vvp sim/mc_pi_tb
