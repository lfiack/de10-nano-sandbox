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

# Orientation de la bulle : AXE 0 = X, 1 = Y ; INVERSE 1 = sens oppose
AXE     ?= 1
INVERSE ?= 0

ifeq ($(SIM_MODE),1)
  # simulation : I2C a 390 kHz et pas de filtre, pour aller vite
  USER_FLAGS += -DUART0_SIM_MODE
  I2C_CDIV ?= 3
  FILTRE   ?= 0
else
  # carte : I2C a 98 kHz, filtre passe-bas
  I2C_CDIV ?= 15
  FILTRE   ?= 3
endif

USER_FLAGS += -DBAUD_RATE=$(BAUD) -DDELAY_MS=$(DELAY_MS)
USER_FLAGS += -DI2C_CDIV=$(I2C_CDIV) -DFILTRE=$(FILTRE)
USER_FLAGS += -DAXE=$(AXE) -DINVERSE=$(INVERSE)

# Tailles memoire (voir aussi hdl/top.vhd)
USER_FLAGS += -Wl,--defsym,__neorv32_rom_size=16k
USER_FLAGS += -Wl,--defsym,__neorv32_ram_size=8k

include $(NEORV32_HOME)/sw/common/common.mk
