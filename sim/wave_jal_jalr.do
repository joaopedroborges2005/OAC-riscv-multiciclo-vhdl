# Waveform: JAL e JALR (bateria 4).
# Execute no Transcript do ModelSim a partir da pasta raiz do repo:
# do sim/wave_jal_jalr.do
#
# Janela mostrada (140-290 ns):
#   PC=0x0C  jal  x1, subrotina  -> x1 <= 0x10 (PC+4), salta para 0x14
#   PC=0x14  addi x5, x0, 0x55
#   PC=0x18  jalr x7, x1, 1      -> x7 <= 0x1C, alvo 0x11 vira 0x10
#   PC=0x10  jal  x0, fim        -> salta para 0x1C sem gravar (rd = x0)

do sim/compilar_top.do

vsim -gBATERIA=4 -gARQ_CODIGO=tests/04_upper_jumps/code.txt -gARQ_DADOS=tests/04_upper_jumps/data.txt work.tb_riscv_multiciclo

set T /tb_riscv_multiciclo/dut
add wave -divider Controle
add wave $T/clk
add wave $T/u_controle/estado
add wave -radix hex $T/pc
add wave -radix hex $T/ir
add wave -divider {Endereco de destino}
add wave -radix binary $T/OrigAULA $T/OrigBULA
add wave -radix hex $T/ula_res $T/saida_ula
add wave $T/OrigPC $T/EscrevePC
add wave -radix hex $T/pc_next
add wave -divider {Gravacao de rd = PC+4}
add wave $T/EscreveReg
add wave -radix binary $T/Mem2Reg
add wave -radix unsigned $T/ir(11:7)
add wave -radix hex $T/reg_dado_escrita
add wave -radix hex $T/u_banco_regs/registradores(1)
add wave -radix hex $T/u_banco_regs/registradores(7)

run -all
wave zoom range 140ns 290ns
