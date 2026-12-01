.text
    lui  x1,  0xFF000       # x1  <= 0xFF000000 (valor negativo)
    addi x2,  x0, 4         # x2  <= 4
    addi x3,  x0, 36        # x3  <= 36 (0x24 -> 5 bits inferiores = 4)
    addi x4,  x0, 15        # x4  <= 0x0000000F (valor positivo)

    # Shifts com shamt = 4
    sll  x5,  x1, x2        # x5  <= 0xF0000000 (0xFF000000 << 4)
    srl  x6,  x1, x2        # x6  <= 0x0FF00000 (preenche com 0)
    sra  x7,  x1, x2        # x7  <= 0xFFF00000 (preserva bit de sinal 1)
    sra  x8,  x4, x2        # x8  <= 0x00000000 (positivo: preenche com 0)

    # Shifts com rs2 = 36 (deve usar apenas B(4 downto 0) = 4)
    sll  x9,  x4, x3        # x9  <= 0x000000F0
    srl  x10, x1, x3        # x10 <= 0x0FF00000
    sra  x11, x1, x3        # x11 <= 0xFFF00000

    # Shift por 0
    sll  x12, x1, x0        # x12 <= 0xFF000000
halt:
    jal  x0, halt