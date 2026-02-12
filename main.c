/**
 * BIOS video interrupt example
 * Ron Munitz, The PSCG 2014
 *
 * This code shows how to clear the screan, jump to the middle, and write a string, illustrating GCC inline assembly
 */

__asm__(".code16gcc\n");	// Force real mode (16-bits)
__asm__("jmpl $0, $main\n");	// far jump to segment 0 - don't take risks on current processor state			

void main() {
    static const char* str = "\x1b[32mThe PSCG MBR Program\x1b[0m";	// static const --> goes into rodata
    unsigned char color = 0x4F;	// lower 4 bits - foreground. upper 4 bits - background
    
    // Total columns = 80. Visible text = 20 chars.
    // (80 - 20) / 2 = 30.
    unsigned char col = 30; 
    unsigned char row = 12; // Middle of 25 rows

    // Clear screen and set video mode (80x25 Text)
    // AH=0x0 - set video mode ; AL=0x3 - 80x25
    __asm__ __volatile__ ("int $0x10" : : "a"(0x0003));			

    while (*str) {
        // Handle ANSI escape codes (only looking at green in this example)
        if (*str == 0x1b) {
            str++;
            if (*str == '[') {
                str++;
                if (str[0] == '3' && str[1] == '2' && str[2] == 'm') {
                    color = 0x42; str += 3; continue;
                } else if (str[0] == '0' && str[1] == 'm') {
                    color = 0x47; str += 2; continue;
                }
            }
        }

        // Set cursor position
        // AH=0x2, BH=0x0 (Page), DH=Row, DL=Column
        __asm__ __volatile__ (
            "int $0x10"
            :
            : "a" (0x02 << 8), "b" (0), "d" ((row << 8) | col)
        );

        // Write character with attribute
        // AH=0x9, AL=Char, BL=Color, CX=Count (1 byte in our example, we write them one by one)
        __asm__ __volatile__ (
            "int $0x10"
            :
            : "a" ((0x09 << 8) | (unsigned char)*str), "b" (color), "c" (1)
        );

        col++;
        str++;
    }

    while(1);  // Keep the CPU busy, prevent it from executing possibly random garbage
}
