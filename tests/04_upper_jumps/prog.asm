.text
    auipc x10, 2          # x10 <= 0x00002000 (PC=0x00 + 0x2000)
    auipc x11, 2          # x11 <= 0x00002004 (PC=0x04 + 0x2000)
    lui   x8, 0x12345     # x8  <= 0x12345000
    jal   x1, subrotina   # x1  <= 0x00000010, salta p/ 0x14
    jal   x0, fim         # salta p/ 0x1C apos retorno (x0 permanece 0)
subrotina:
    addi  x5, x0, 0x055   # x5  <= 0x00000055
    jalr  x7, x1, 1       # alvo bruto 0x11, retorna p/ 0x10 e grava 0x1C em x7
fim:
    addi  x6, x5, 1       # x6  <= 0x00000056
halt:
    jal   x0, halt
