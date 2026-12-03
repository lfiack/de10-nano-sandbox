# Programme embarque : produit neorv32_imem_image.vhd dans ce dossier

NEORV32_HOME ?= ../../neorv32

# Prefixe du compilateur : xPack si present, sinon paquet Arch/Manjaro
ifeq ($(origin RISCV_PREFIX),undefined)
  ifeq ($(shell command -v riscv-none-elf-gcc),)
    RISCV_PREFIX = riscv64-elf-
  endif
endif

MARCH  = rv32i_zicsr_zifencei
EFFORT = -Os

# Reglages (surchargeables depuis le Makefile parent)
SIM_MODE ?= 1
BAUD     ?= 19200
DELAY_MS ?= 0

USER_FLAGS += -DBAUD_RATE=$(BAUD) -DDELAY_MS=$(DELAY_MS)
ifeq ($(SIM_MODE),1)
  USER_FLAGS += -DUART0_SIM_MODE
endif

# Tailles memoire (voir aussi hdl/top.vhd)
USER_FLAGS += -Wl,--defsym,__neorv32_rom_size=16k
USER_FLAGS += -Wl,--defsym,__neorv32_ram_size=8k

include $(NEORV32_HOME)/sw/common/common.mk
