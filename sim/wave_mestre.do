# Waveform: fim do teste mestre (bateria 10), com o PC parado no laco final.
# Execute no Transcript do ModelSim a partir da pasta raiz do repo:
# do sim/wave_mestre.do

do sim/compilar_top.do

vsim -gBATERIA=10 -gARQ_CODIGO=tests/10_mestre/code.txt -gARQ_DADOS=tests/10_mestre/data.txt work.tb_riscv_multiciclo

set T /tb_riscv_multiciclo/dut
set R $T/u_banco_regs/registradores
add wave -divider Controle
add wave $T/clk
add wave $T/u_controle/estado
add wave -radix hex $T/pc
add wave -radix hex $T/ir
add wave -divider {Escrita no banco}
add wave $T/EscreveReg
add wave -radix unsigned $T/ir(11:7)
add wave -radix hex $T/reg_dado_escrita
add wave -divider {Registradores finais}
foreach {nome idx} {ra 1 t0 5 t1 6 t2 7 s1 9 a0 10 a1 11 a2 12 a3 13 s6 22 s7 23 s8 24 t3 28 t4 29 t5 30} {
    add wave -radix hex -label $nome ${R}($idx)
}
add wave -radix hex -label {Mem[0x2008]} $T/u_memoria/palavras(2050)

run -all
set fim [lindex [split $now " "] 0]
wave zoom range [expr {$fim - 300}]ns ${fim}ns
