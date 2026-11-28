# Execute no terminal Transcript do ModelSim a partir da pasta raiz do repo:
# do sim/run.do

if {[file exists work]} {
    vdel -lib work -all
}
vlib work

# 1. Pacote compartilhado
vcom -2008 rtl/pkg_riscv.vhd

# 2. Execucao (Joao Borges)
vcom -2008 rtl/execucao/ula.vhd
vcom -2008 rtl/execucao/controle_ula.vhd
vcom -2008 rtl/execucao/imm_gen.vhd

# 3. Memoria, Registradores e Muxes (Marina)
vcom -2008 rtl/memoria_regs/reg32.vhd
vcom -2008 rtl/memoria_regs/mux2_32.vhd
vcom -2008 rtl/memoria_regs/mux3_32.vhd
vcom -2008 rtl/memoria_regs/mux4_32.vhd
vcom -2008 rtl/memoria_regs/banco_registradores.vhd
vcom -2008 rtl/memoria_regs/memoria.vhd

# 4. Controle / FSM (Joao Filipe)
vcom -2008 rtl/controle/controle.vhd

# 5. Top-Level (Joao Borges)
vcom -2008 rtl/top_level.vhd

# 6. Testbench (descomentar na Fase 3)
# vcom -2008 tb/tb_riscv_multiciclo.vhd
# vsim work.tb_riscv_multiciclo
# add wave -r /*
# run 1000 ns