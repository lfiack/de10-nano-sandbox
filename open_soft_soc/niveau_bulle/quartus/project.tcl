# Cree le projet Quartus dans le dossier courant (build/)
# usage : quartus_sh -t ../project.tcl <projet>

set project [lindex $quartus(args) 0]
set quartus_dir [file dirname [file normalize [info script]]]
set root        [file dirname $quartus_dir]
set neorv32     [file normalize $root/../neorv32]
set imem_image  $root/sw/neorv32_imem_image.vhd

project_new $project -overwrite

set_global_assignment -name FAMILY "Cyclone V"
set_global_assignment -name DEVICE 5CSEBA6U23I7
set_global_assignment -name TOP_LEVEL_ENTITY de10_top
set_global_assignment -name PROJECT_OUTPUT_DIRECTORY output_files
set_global_assignment -name VHDL_INPUT_VERSION VHDL_2008
set_global_assignment -name NUM_PARALLEL_PROCESSORS ALL

# Coeur NEORV32, avec notre image memoire a la place de celle d'origine
set f [open $neorv32/rtl/file_list_core.f r]
foreach line [split [read $f] "\n"] {
  set line [string trim $line]
  if {$line eq ""} continue
  if {[string match *neorv32_imem_image.vhd $line]} {
    set path $imem_image
  } else {
    set path [string map [list {$NEORV32_HOME} $neorv32] $line]
  }
  set_global_assignment -name VHDL_FILE $path -library neorv32
}
close $f

set_global_assignment -name VHDL_FILE $root/hdl/top.vhd
set_global_assignment -name VHDL_FILE $root/hdl/de10_top.vhd
set_global_assignment -name SDC_FILE  $quartus_dir/de10.sdc

source $quartus_dir/pins.tcl

export_assignments
project_close
