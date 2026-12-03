# Compilation Quartus et configuration du FPGA

PROJECT := de10_niveau
BUILD   := build
SOF     := $(BUILD)/output_files/$(PROJECT).sof

# Periode d'echantillonnage du capteur (ms)
FPGA_DELAY_MS ?= 10

# JTAG : cable (numero ou nom) et position du FPGA dans la chaine
# (sur DE10-Nano, le composant 1 est le HPS, le 2 est le FPGA)
CABLE  ?= 1
DEVICE ?= 2

.PHONY: all sw compile prog cables clean

all: compile

# programme pour la carte
sw:
	$(MAKE) -C ../sw clean
	$(MAKE) -C ../sw image SIM_MODE=0 DELAY_MS=$(FPGA_DELAY_MS)

# le programme est inclus dans le bitstream : on recompile tout
compile: sw
	mkdir -p $(BUILD)
	cd $(BUILD) && quartus_sh -t ../project.tcl $(PROJECT)
	cd $(BUILD) && quartus_sh --flow compile $(PROJECT)

# ne recompile pas : faire "make" avant
prog:
	@test -f $(SOF) || { echo "$(SOF) absent : lancer make d'abord"; exit 1; }
	quartus_pgm -c "$(CABLE)" -m jtag -o "p;$(SOF)@$(DEVICE)"

cables:
	jtagconfig

clean:
	rm -rf $(BUILD)
