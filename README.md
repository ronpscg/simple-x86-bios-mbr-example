# A simple x86 MBR example

The objective of this repository is to build and boot a valid drive with MBR using QEMU.

It consists of:
- a C file using GNU inline assembly to print (colored) text and demonstrate video routines (interrupt 0x10)
- a linker file loading the C file instructing to expect code to be run from address 0x7C00
- a Makefile
