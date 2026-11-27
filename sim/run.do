# Execute no terminal Transcript do ModelSim a partir da pasta raiz do repo:
# do sim/run.do

if {[file exists work]} {
    vdel -lib work -all
}
vlib work

# 1. Pacote compartilhado
vcom -2008 rtl/pkg_riscv.vhd

# 2. Descomentar conforme os modulos forem criados:
# vcom -2008 rtl/execucao/ula.vhd
# vcom -2008 rtl/execucao/controle_ula.vhd
# vcom -2008 rtl/execucao/imm_gen.vhd
# vcom -2008 rtl/memoria_regs/memoria.vhd
# vcom -2008 rtl/memoria_regs/banco_registradores.vhd
# vcom -2008 rtl/controle/controle.vhd
# vcom -2008 rtl/top_level.vhd
# vcom -2008 tb/tb_riscv_multiciclo.vhd

# vsim work.tb_riscv_multiciclo
# add wave -r /*
# run 500 ns