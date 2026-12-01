# Waveform: um branch tomado e um nao tomado (bateria 9).
# Execute no Transcript do ModelSim a partir da pasta raiz do repo:
# do sim/wave_branch.do
#
# Janela mostrada (180-400 ns):
#   PC=0x14  blt x1, x2, t10   (-1 < 1)  -> TOMADO, PC vai para 0x1C
#   PC=0x24  blt x2, x1, e11   (1 < -1)  -> NAO tomado, PC segue para 0x28

do sim/compilar_top.do

vsim -gBATERIA=9 -gARQ_CODIGO=tests/09_grupo_branch/code.txt -gARQ_DADOS=tests/09_grupo_branch/data.txt work.tb_riscv_multiciclo

set T /tb_riscv_multiciclo/dut
add wave -divider Controle
add wave $T/clk
add wave $T/u_controle/estado
add wave -radix hex $T/pc
add wave -radix hex $T/ir
add wave -divider Comparacao
add wave -radix hex $T/reg_a $T/reg_b
add wave -radix binary $T/alu_ctrl
add wave -radix hex $T/ula_res
add wave $T/zero
add wave -divider {Decisao do desvio}
add wave $T/EscrevePCCond $T/EscrevePC $T/pc_en
add wave -radix hex $T/pc_next

run -all
wave zoom range 180ns 400ns
