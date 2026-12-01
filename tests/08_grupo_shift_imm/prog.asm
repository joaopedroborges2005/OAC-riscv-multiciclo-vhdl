.text
    lui  x1,  0xFF000       # x1  <= 0xFF000000 (valor negativo)
    addi x4,  x0, 15        # x4  <= 0x0000000F (valor positivo)

    slli x5,  x1, 4         # x5  <= 0xF0000000
    srli x6,  x1, 4         # x6  <= 0x0FF00000 (preenche com 0)
    srai x7,  x1, 4         # x7  <= 0xFFF00000 (preserva sinal; IR[30]=1)
    srai x8,  x4, 2         # x8  <= 0x00000003 (positivo)

    # Extremos de shamt
    slli x9,  x4, 31        # x9  <= 0x80000000
    srli x10, x1, 31        # x10 <= 0x00000001
    srai x11, x1, 31        # x11 <= 0xFFFFFFFF
    slli x12, x1, 0         # x12 <= 0xFF000000

    # Regressao: ADDI com IR[30]=1 continua sendo soma (nao vira shift/sub)
    addi x13, x0, -1024     # x13 <= 0xFFFFFC00
halt:
    jal  x0, halt
