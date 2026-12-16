# 8-Bit CPU
### UCLA Digital Tapeout F26 Capstone

### Helpful Commands
To run CPU testbench:
`iverilog -g2012 -Wall -o build/cpu_tb -s cpu_tb   src/pkg/cpu_pkg.sv src/*.sv src/custom_spi_slave/*.sv tb/cpu_tb.sv && vvp build/cpu_tb`

To run SV linter:
`verilator --lint-only -Wall src/pkg/cpu_pkg.sv src/*.sv src/custom_spi_slave/*.sv --top-module cpu`