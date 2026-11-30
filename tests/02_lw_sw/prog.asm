.data
vet: .word 15, 63

.text
    lui  x8, 2            # x8  <= 0x00002000
    lw   x9,  0(x8)       # x9  <= 15 (0x0F)
    lw   x10, 4(x8)       # x10 <= 63 (0x3F)
    add  x11, x9, x10     # x11 <= 78 (0x4E)
    sw   x11, 8(x8)       # Mem[0x2008] <= 78
    lw   x12, 8(x8)       # x12 <= 78 (confirma escrita/leitura)
halt:
    jal  x0, halt