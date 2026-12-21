# Clock constraint: 80 MHz
create_clock -name clk -period 12.500 [get_ports clk]

# Input timing constraints
set_input_delay -clock clk -max 2.000 [get_ports {A[*] B[*] opcode[*] enable rst}]
set_input_delay -clock clk -min 0.000 [get_ports {A[*] B[*] opcode[*] enable rst}]

# Output timing constraints
set_output_delay -clock clk -max 2.000 [all_outputs]
set_output_delay -clock clk -min 0.000 [all_outputs]