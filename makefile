#====================================================================================================
# STM32F103C8T6 Bare-Metal basic file
# out-of-source build, dependency generation, flash, size
#====================================================================================================

# Toolchain
CC            ?= arm-none-eabi-gcc
OBJCOPY       ?= arm-none-eabi-objcopy
OBJDUMP       ?= arm-none-eabi-objdump
SIZE          ?= arm-none-eabi-size
AS            ?= arm-none-eabi-gcc
GDB           ?= arm-none-eabi-gdb
FLASH         ?= st-flash

#Project Layout
BUILD_DIR     := Build
ELF           := $(BUILD_DIR)/firmware.elf
BIN           := $(BUILD_DIR)/firmware.bin
HEX           := $(BUILD_DIR)/firmware.hex

CORE_DIR      := Core
DRIVERS_DIR   := Drivers
STARTUP_DIR   := Startup
LINKER_DIR    := Linker

LINKER_SCRIPT := $(LINKER_DIR)/STM32F103C8.ld
STARTUP_SRC   := $(STARTUP_DIR)/startup_stm32f103c8tx.s

# Source discovery (recursive across listed dirs)
SRCS          := $(shell find $(CORE_DIR) $(DRIVERS_DIR) -name '*.c' 2>/dev/null)

# Object paths: preserve tree under build/
OBJS          := $(patsubst %.c,$(BUILD_DIR)/%.o,$(SRCS))

# Add startup object (from .s)
STARTUP_OBJ   := $(patsubst %.s,$(BUILD_DIR)/%.o,$(STARTUP_SRC))
OBJS          := $(OBJS) $(STARTUP_OBJ)

# Dependency file (.d)
DEPS          := $(OBJS:.o=.d)

# MCU flags
CFLAGS        := -march=cortex-m3
CFLAGS        += -std=gnu11 -Wall -Wextra -O2 -ffunction-sections -fdata-sections
CFLAGS        += -g -fno-common
CFLAGS        += -MMD -MP

# include directories
CFLAGS       += -I$(CORE_DIR)/inc -I$(DRIVERS_DIR)/inc

LDFLAGS      := -T$(LINKER_SCRIPT) -nostartfiles -Wl,--gc-sections

# Default goal
.PHONY: all
.DEFAULT_GOAL:= all

#=============================================================================================
#Targets
#=============================================================================================

all: $(ELF) $(BIN) $(HEX)
	@echo "===Build complete==="
	@$(SIZE) $(ELF)

# LINK ELF
$(ELF): $(OBJS) | $(BUILD_DIR)
	@echo "[LD] linking $@"
	$(CC) $(CFLAGS) $(OBJS) -o $@ $(LDFLAGS)

# ELF ---> BIN
$(BIN): $(ELF)
	@echo "[OBJCOPY] Creating binary $@"
	$(OBJCOPY) -O binary $< $@

# ELF ---> HEX (Intel Hex)
$(HEX): $(ELF)
	@echo "(OBJCOPY Crating hex $@"
	$(OBJCOPY) -O ihex $< $@

# Generic rule: build object from C source, preserving directory structure unde build/
# Example: Core/src/main.c  --> build/Core/src/main.o
$(BUILD_DIR)/%.o: %.c | $(BUILD_DIR)
	@mkdir -p $(dir $@)
	@echo "[CC] $< -> $@"
	$(CC) $(CFLAGS) -c $< -o $@

# Rule: assemble .s -> .o
$(BUILD_DIR)/%.o: %.s | $(BUILD_DIR)
	@mkdir -p $(dir $@)
	@echo "[AS] $< -> $@"
	$(AS) $(MCU) -x assembler-with-cpp -c $< -o $@

# ensure build dir exists
$(BUILD_DIR):
	@mkdir -p $(BUILD_DIR)

# include generated dependency files (ignor missing)
-include $(DEPS)

#==========================================================================================
# Flashing / Debug ? Utilities
#==========================================================================================
.PHONY: flash
flash: $(BIN)
	@echo "[FLASH] Writing $(BIN) to MCU..."
	$(FLASH) write $(BIN) 0x8000000
	@echo "[FLASH] Done."

.PHONY: size
size: $(ELF)
	@$(SIZE) $(ELF)

.PHONY: disasm
disasm: $(ELF)
	@$(OBJDUMP) -d $(ELF) > $(BUILD_DIR)/firmware.disasm
	@echo "[DISASM] saved to $(BUILD_DIR)/firmware.disasm"

.PHONY: debug
debug: $(ELF)
	@echo "[GDB] start gdb for $(ELF)"
	$(GDB) $(ELF)

.PHONY: rebuild
rebuild: clean all

.PHONY: clean
cleam:
	@echo "[CLEAN] Removing build files..."
	@rm -rf $(Build_DIR)
	@echo "[CLEAN] Done."

# Print variables helper
.PHONY: info
info:
	@echo "CC = $(CC)"
	@echo "CFLAGS = $(CFLAGS)"
	@echo "LDFLAGS = $(LDFLAGS)"
	@echo "SRCS =" 
	@printf " %s\n" $(SRCS)
	@echo "OBJS ="
	@printf" %s\n" $(OBJS)


# end of makefile


























