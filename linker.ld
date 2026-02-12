/**
 * Linker script for a simple BIOS video example
 * Ron Munitz, The PSCG 2014
 *
 * The idea here is to build something that would fit into an MBR (512 bytes) and run it on an x86 device (via USB, disk, ...), most likely a QEMU one.
 *
 * Note: *do not* use // comments - the GNU linker does not accept them!
 */
OUTPUT_FORMAT("binary")  /* Tell GCC to not create an ELF, but rather a binary without containers */
SECTIONS
{
    /* 0x7c00 is an agreed legacy value. the BIOS jumps to this address first. It is far enough from the Interrupt Vector Table (0x0-0x3FF), and from the BIOS data area (0x400 - 0x4FF), 
     * and still allows place for some RAM For the OS in the 16 bit / 640KiB RAM world
     * One could use the free space to relocate. we will not show this in this (relatively) simple example.
     */

     /*
     * . = ...  - sets the location counter. So the text segments starts from there.
     **/
    . = 0x7c00;
    .text : {
        *(.text)
        *(.rodata*)  /* static const char* strings from the C program go here  */
        *(.data)
    }
    
    /*BIOS looks for this magic number at bytes 511 and 512 (end of first sector)- or otherwise decides the disk is not bootable */
    . = 0x7c00 + 510;
    .magic : {
        SHORT(0xaa55);
    }
}
