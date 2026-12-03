# Niveau a bulle : compilation du programme C et simulation GHDL

NEORV32_HOME := $(abspath ../neorv32)
BUILD        := build
GHDL         ?= ghdl

# SIM_MODE 1 : printf direct dans la console, 0 : vraie liaison serie
SIM_MODE  ?= 1
BAUD      ?= 19200
# DELAY_MS : attente entre deux affichages
DELAY_MS  ?= 0
STOP_TIME ?= 5ms

GHDL_FLAGS := --std=08 --workdir=. -P.
IMEM_IMAGE := $(abspath sw/neorv32_imem_image.vhd)

# Sources du coeur dans l'ordre d'analyse, avec notre image memoire
# a la place de celle fournie par NEORV32
CORE_SRC = $(shell sed -e 's|^.*neorv32_imem_image\.vhd|$(IMEM_IMAGE)|' \
                       -e 's|\$$NEORV32_HOME|$(NEORV32_HOME)|' \
                       $(NEORV32_HOME)/rtl/file_list_core.f)

TB_SRC = $(NEORV32_HOME)/sim/sim_uart_rx.vhd $(abspath hdl/top.vhd sim/adxl345_model.vhd sim/tb_top.vhd)

RUN_FLAGS = -gBAUD_RATE=$(BAUD) --stop-time=$(STOP_TIME) \
            --ieee-asserts=disable --assert-level=error --max-stack-alloc=0

export SIM_MODE BAUD DELAY_MS

.PHONY: help sw elab sim wave fpga prog clean

help:
	@echo "make sw     compile le programme C"
	@echo "make sim    compile et simule"
	@echo "make wave   idem, avec chronogrammes dans $(BUILD)/wave.ghw"
	@echo "make fpga   compile le FPGA avec Quartus"
	@echo "make prog   configure le FPGA par JTAG"
	@echo "make clean  efface les fichiers generes"
	@echo "Options : SIM_MODE=$(SIM_MODE) BAUD=$(BAUD) DELAY_MS=$(DELAY_MS) STOP_TIME=$(STOP_TIME)"

# recompile a chaque fois, pour prendre en compte les options
sw:
	$(MAKE) -C sw clean
	$(MAKE) -C sw image

elab: sw
	rm -rf $(BUILD)
	mkdir -p $(BUILD)
	cd $(BUILD) && $(GHDL) -a $(GHDL_FLAGS) --work=neorv32 $(CORE_SRC)
	cd $(BUILD) && $(GHDL) -a $(GHDL_FLAGS) --work=work $(TB_SRC)
	cd $(BUILD) && $(GHDL) -e $(GHDL_FLAGS) tb_top

sim: elab
	cd $(BUILD) && $(GHDL) -r $(GHDL_FLAGS) tb_top $(RUN_FLAGS)

wave: elab
	cd $(BUILD) && $(GHDL) -r $(GHDL_FLAGS) tb_top $(RUN_FLAGS) --wave=wave.ghw

# Quartus : voir quartus/Makefile
fpga:
	$(MAKE) -C quartus

prog:
	$(MAKE) -C quartus prog

clean:
	$(MAKE) -C sw clean
	$(MAKE) -C quartus clean
	rm -rf $(BUILD)
