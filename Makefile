# Variables
CC = gcc
LD = ld
CFLAGS = -m32 -march=i386 -ffreestanding -fno-PIE -nostdlib -fno-stack-protector -fno-asynchronous-unwind-tables
LDFLAGS = -m elf_i386 -T linker.ld
TARGET = boot.bin

.PHONY: all run run-no-gui clean

# Default target
all: $(TARGET)

# Compile C source to object file
main.o: main.c
	$(CC) $(CFLAGS) -c main.c -o main.o

# Link object file into raw binary
$(TARGET): main.o linker.ld
	$(LD) $(LDFLAGS) main.o -o $(TARGET)

# Run in QEMU
run: $(TARGET)
	qemu-system-x86_64 -drive format=raw,file=$(TARGET)

# Run in QEMU with no graphics - assuming ncurses is installed (i.e.: use the video routines, not the serial interface)
run-no-gui: $(TARGET)
	qemu-system-x86_64 -nographic -drive format=raw,file=$(TARGET)

# Clean up build files
clean:
	rm -f *.o $(TARGET)
