.text
    # Casos do programa-base do professor
    ori  a0, zero, 0xFF     # x10 <= 0x000000FF (ORI positivo)
    andi a1, a0, 0xF0       # x11 <= 0x000000F0 (ANDI positivo)
    xori a2, a0, -1         # x12 <= 0xFFFFFF00 (XORI negativo: inversao bitwise)
    ori  a3, a1, 0x7FF      # x13 <= 0x000007FF (ORI positivo)

    # Casos extras: imediato negativo em ORI/ANDI e positivo em XORI
    ori  a4, a1, -256       # x14 <= 0xFFFFFFF0 (0x000000F0 | 0xFFFFFF00)
    andi a5, a4, -128       # x15 <= 0xFFFFFF80 (0xFFFFFFF0 & 0xFFFFFF80)
    xori a6, a3, 0x0FF      # x16 <= 0x00000700 (0x000007FF ^ 0x000000FF)
halt:
    jal  x0, halt