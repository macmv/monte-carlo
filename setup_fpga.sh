#!/bin/bash
# Create (or recreate) the Vivado project from fpga/src without building it.
# WARNING: wipes fpga/project_main/ -- export your block design first
# (write_bd_tcl -force fpga/src/bd/design_main.tcl).
#
# Usage: ./setup_fpga.sh          create project only
#        ./setup_fpga.sh --open   create project, then open it in the GUI

set -euo pipefail

set +u
source /tools/Xilinx/Vivado/2024.2/settings64.sh
set -u
export XILINXD_LICENSE_FILE=2100@localhost

cd "$(dirname "$0")/fpga"
vivado -mode batch -nojournal -nolog -source create.tcl

if [[ "${1:-}" == "--open" ]]; then
    vivado -nojournal -nolog project_main/project_main.xpr &
fi
