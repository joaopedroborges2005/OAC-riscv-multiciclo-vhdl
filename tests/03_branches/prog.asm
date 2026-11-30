.text
    addi x5, x0, -2       # x5 <= -2
beqsim:
    addi x5, x5, 2        # x5 <= 0 (desvia), depois 2 (nao desvia)
    beq  x5, x0, beqsim
bnesim:
    addi x5, x5, -1       # x5 <= 1 (desvia), depois 0 (nao desvia)
    bne  x5, x0, bnesim
    addi x6, x0, 0x0AA    # marcador de conclusao
halt:
    jal  x0, halt