create_clock -name clk50 -period 20.000 [get_ports {clk50}]
derive_clock_uncertainty

# entrees et sorties asynchrones
set_false_path -from [get_ports {rst_n}]
set_false_path -to   [get_ports {led[*]}]

# I2C lent, resynchronise dans le controleur
set_false_path -from [get_ports {adxl_scl adxl_sda}]
set_false_path -to   [get_ports {adxl_scl adxl_sda adxl_ncs adxl_sdo}]
