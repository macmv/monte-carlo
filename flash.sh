#!/bin/bash
# Build everything and run it on the Cora Z7 over JTAG.
# Board: boot jumper set to JTAG, USB plugged in.
#
# Usage: ./flash.sh          build hardware + software, then flash
#        ./flash.sh --sw     skip the Vivado build (only main.c changed)

set -euo pipefail
cd "$(dirname "$0")"

if [[ "${1:-}" != "--sw" ]]; then
    ./build_fpga.sh
fi

# Xilinx settings scripts reference unset vars
set +u
source /tools/Xilinx/Vitis/2024.2/settings64.sh
set -u

cd vitis
vitis -s build_sw.py
xsdb run_jtag.tcl

echo "Flashed. UART: picocom -b 115200 /dev/ttyUSB1"
