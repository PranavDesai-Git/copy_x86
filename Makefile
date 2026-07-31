ASM=nasm
ASMFLAGS=-f elf64 -g -F dwarf
LD=ld
SRC_DIR=src
BUILD_DIR=build
TARGET=$(BUILD_DIR)/app

SRCS=$(wildcard $(SRC_DIR)/*.asm)
OBJS=$(patsubst $(SRC_DIR)/%.asm,$(BUILD_DIR)/%.o,$(SRCS))

all: $(TARGET)

$(TARGET): $(OBJS)
	@mkdir -p $(BUILD_DIR)
	$(LD) -o $@ $^

$(BUILD_DIR)/%.o: $(SRC_DIR)/%.asm
	@mkdir -p $(BUILD_DIR)
	$(ASM) $(ASMFLAGS) -o $@ $<

debug: all
	gdb -tui -ex "set disassembly-flavor intel" -ex "layout asm" $(TARGET)

clean:
	rm -rf $(BUILD_DIR)

.PHONY: all debug clean
