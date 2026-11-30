.text
    addi x1,  x0, 0x7F0   # x1  <= 0x000007F0
    addi x2,  x0, 0x0FF   # x2  <= 0x000000FF
    add  x3,  x1, x2      # x3  <= 0x000008EF
    sub  x4,  x1, x2      # x4  <= 0x000006F1
    and  x5,  x2, x1      # x5  <= 0x000000F0
    or   x6,  x2, x1      # x6  <= 0x000007FF
    xor  x7,  x2, x1      # x7  <= 0x0000070F
    addi x8,  x0, -1      # x8  <= 0xFFFFFFFF (testa IR[30]=1 no ADDI)
    addi x9,  x0, 1       # x9  <= 0x00000001
    slt  x10, x8, x9      # x10 <= 1 (-1 < 1)
    slt  x11, x9, x8      # x11 <= 0 ( 1 < -1)
halt:
    jal  x0, halt