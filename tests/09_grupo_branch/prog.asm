# Cada registrador x10..x20 termina em 1 se o desvio se comportou certo
# e em 0x0EE se seguiu o caminho errado.
.text
    addi x1, x0, -1         # x1 <= 0xFFFFFFFF (-1 com sinal / maximo sem sinal)
    addi x2, x0, 1          # x2 <= 1
    addi x3, x0, 5          # x3 <= 5
    addi x4, x0, 5          # x4 <= 5

    # BLT tomado: -1 < 1
    addi x10, x0, 0x0EE
    blt  x1, x2, t10
    jal  x0, n10
t10:addi x10, x0, 1
n10:
    # BLT nao tomado: 1 < -1 e falso
    addi x11, x0, 1
    blt  x2, x1, e11
    jal  x0, n11
e11:addi x11, x0, 0x0EE
n11:
    # BGE tomado: 1 >= -1
    addi x12, x0, 0x0EE
    bge  x2, x1, t12
    jal  x0, n12
t12:addi x12, x0, 1
n12:
    # BGE tomado na igualdade: 5 >= 5
    addi x13, x0, 0x0EE
    bge  x3, x4, t13
    jal  x0, n13
t13:addi x13, x0, 1
n13:
    # BGE nao tomado: -1 >= 1 e falso
    addi x14, x0, 1
    bge  x1, x2, e14
    jal  x0, n14
e14:addi x14, x0, 0x0EE
n14:
    # BLTU tomado: 1 <u 0xFFFFFFFF
    addi x15, x0, 0x0EE
    bltu x2, x1, t15
    jal  x0, n15
t15:addi x15, x0, 1
n15:
    # BLTU nao tomado: 0xFFFFFFFF <u 1 e falso
    addi x16, x0, 1
    bltu x1, x2, e16
    jal  x0, n16
e16:addi x16, x0, 0x0EE
n16:
    # BGEU tomado: 0xFFFFFFFF >=u 1
    addi x17, x0, 0x0EE
    bgeu x1, x2, t17
    jal  x0, n17
t17:addi x17, x0, 1
n17:
    # BGEU nao tomado: 1 >=u 0xFFFFFFFF e falso
    addi x18, x0, 1
    bgeu x2, x1, e18
    jal  x0, n18
e18:addi x18, x0, 0x0EE
n18:
    # BGEU tomado na igualdade: 5 >=u 5
    addi x19, x0, 0x0EE
    bgeu x3, x4, t19
    jal  x0, n19
t19:addi x19, x0, 1
n19:
    # BLTU nao tomado na igualdade: 5 <u 5 e falso
    addi x20, x0, 1
    bltu x3, x4, e20
    jal  x0, n20
e20:addi x20, x0, 0x0EE
n20:
    # Laco com desvio para tras: x21 conta de 0 ate 5
    addi x21, x0, 0
laco:
    addi x21, x21, 1
    blt  x21, x3, laco      # x21 <= 5 ao sair
halt:
    jal  x0, halt
