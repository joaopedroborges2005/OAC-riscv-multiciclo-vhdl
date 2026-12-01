# Waveform: LW e SW em 0x2000 (bateria 2).
# Execute no Transcript do ModelSim a partir da pasta raiz do repo:
# do sim/wave_lw_sw.do
#
# Janela mostrada (60-300 ns):
#   PC=0x04  lw  x9,  0(x8)   -> x9  <= 0x0F   (5 ciclos)
#   PC=0x08  lw  x10, 4(x8)   -> x10 <= 0x3F
#   PC=0x0C  add x11, x9, x10 -> x11 <= 0x4E
#   PC=0x10  sw  x11, 8(x8)   -> Mem[0x2008] <= 0x4E (4 ciclos)
#   PC=0x14  lw  x12, 8(x8)   -> x12 <= 0x4E

do sim/compilar_top.do

vsim -gBATERIA=2 -gARQ_CODIGO=tests/02_lw_sw/code.txt -gARQ_DADOS=tests/02_lw_sw/data.txt work.tb_riscv_multiciclo

set T /tb_riscv_multiciclo/dut
add wave -divider Controle
add wave $T/clk
add wave $T/u_controle/estado
add wave -radix hex $T/pc
add wave -radix hex $T/ir
add wave -divider Memoria
add wave $T/IouD $T/LeMem $T/EscreveMem
add wave -radix hex $T/mem_endereco $T/mem_dado_leitura $T/mdr $T/reg_b
add wave -radix hex -label {Mem[0x2008]} $T/u_memoria/palavras(2050)
add wave -divider {Escrita no banco}
add wave $T/EscreveReg
add wave -radix binary $T/Mem2Reg
add wave -radix unsigned $T/ir(11:7)
add wave -radix hex $T/reg_dado_escrita

run -all
wave zoom range 60ns 300ns
