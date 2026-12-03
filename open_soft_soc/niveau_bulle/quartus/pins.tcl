# Broches : DE10-Nano + carte TELECRAN (J1 = GPIO1, J2 = GPIO0)

# les broches non utilisees restent en haute impedance
set_global_assignment -name RESERVE_ALL_UNUSED_PINS_WEAK_PULLUP "AS INPUT TRI-STATED"

proc pin {name location} {
  set_location_assignment PIN_$location -to $name
  set_instance_assignment -name IO_STANDARD "3.3-V LVTTL" -to $name
}

# DE10-Nano
pin clk50 V11
pin rst_n AH17

# LEDs (J1)
pin led[0] AG28
pin led[1] AE25
pin led[2] AG26
pin led[3] AG25
pin led[4] AG23
pin led[5] AH21
pin led[6] AF22
pin led[7] AG20
pin led[8] AG18
pin led[9] AG15

# A decommenter quand les ports existeront dans de10_top

# Encodeurs
# pin left_pb  AH27
# pin left_a   AF27
# pin left_b   AF28
# pin right_pb AA11
# pin right_a  AA26
# pin right_b  AA13

# ADXL345 (J2), cable en I2C
pin adxl_ncs  W14
pin adxl_scl  Y11
pin adxl_sda  AB26
pin adxl_sdo  AB25
set_instance_assignment -name WEAK_PULL_UP_RESISTOR ON -to adxl_scl
set_instance_assignment -name WEAK_PULL_UP_RESISTOR ON -to adxl_sda

# non utilisees
# pin adxl_int1 Y18
# pin adxl_int2 Y17
