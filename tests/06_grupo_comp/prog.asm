.text
    addi  x1,  x0, -1       # x1  <= 0xFFFFFFFF (-1 signed / max unsigned)
    addi  x2,  x0, 1        # x2  <= 0x00000001
    addi  x3,  x0, 10       # x3  <= 0x0000000A

    # SLTI (signed)
    slti  x4,  x1, 0        # x4  <= 1 (-1 < 0)
    slti  x5,  x2, -1       # x5  <= 0 ( 1 < -1; tambem testa IR[30]=1)
    slti  x6,  x3, 10       # x6  <= 0 (10 < 10)

    # SLTU (unsigned)
    sltu  x7,  x1, x2       # x7  <= 0 (0xFFFFFFFF <u 1)
    sltu  x8,  x2, x1       # x8  <= 1 (1 <u 0xFFFFFFFF)
    sltu  x9,  x2, x2       # x9  <= 0 (1 <u 1)

    # SLTIU (imediato estendido em sinal -> comparado como unsigned)
    sltiu x10, x2, -1       # x10 <= 1 (1 <u 0xFFFFFFFF; caso de borda!)
    sltiu x11, x1, 1        # x11 <= 0 (0xFFFFFFFF <u 1)
    sltiu x12, x0, 1        # x12 <= 1 (0 <u 1)
    sltiu x13, x2, 1        # x13 <= 0 (1 <u 1)
halt:
    jal   x0, halt