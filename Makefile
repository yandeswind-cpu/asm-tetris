CROSS ?= aarch64-none-elf-
AS = $(CROSS)as
LD = $(CROSS)ld
OBJCOPY = $(CROSS)objcopy

all: build/tetris.elf build/tetris.bin

build/tetris.elf: src/tetris.s src/linker.ld
	mkdir -p build
	$(AS) -g src/tetris.s -o build/tetris.o
	$(LD) -T src/linker.ld build/tetris.o -o build/tetris.elf

build/tetris.bin: build/tetris.elf
	$(OBJCOPY) -O binary build/tetris.elf build/tetris.bin

clean:
	rm -f build/*.o build/*.elf build/*.bin

.PHONY: all clean
