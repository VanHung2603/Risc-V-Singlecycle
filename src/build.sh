#!/bin/bash

echo "Compiling..."

riscv64-unknown-elf-gcc \
    -march=rv32i -mabi=ilp32 \
    -nostdlib -nostartfiles \
    -O0 \
    -T linker.ld \
    -o calc.elf calc.c

echo "Generating program.hex..."
riscv64-unknown-elf-objcopy -O binary calc.elf calc.bin
hexdump -v -e '1/1 "%02X\n"' calc.bin > program.hex

echo "Done! program.hex updated."
