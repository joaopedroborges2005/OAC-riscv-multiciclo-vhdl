# Execute no terminal Transcript do ModelSim a partir da pasta raiz do repo:
# do sim/run.do

if {[file exists work]} {
    vdel -lib work -all
}
vlib work

# 1. Pacote compartilhado
vcom -2008 rtl/pkg_riscv.vhd

# 2. Execucao (Joao Borges)
vcom -2008 rtl/execucao/imm_gen.vhd
vcom -2008 rtl/execucao/controle_ula.vhd
vcom -2008 rtl/execucao/ula.vhd

# 3. Memoria, Registradores e Muxes (Marina)
vcom -2008 rtl/memoria_regs/reg32.vhd
vcom -2008 rtl/memoria_regs/mux2_32.vhd
vcom -2008 rtl/memoria_regs/mux3_32.vhd
vcom -2008 rtl/memoria_regs/mux4_32.vhd
vcom -2008 rtl/memoria_regs/banco_registradores.vhd
vcom -2008 rtl/memoria_regs/memoria.vhd

# 4. Controle / FSM (Joao Filipe)
vcom -2008 rtl/controle/controle.vhd

# 5. Top-Level e Testbench Integrado
vcom -2008 rtl/top_level.vhd
vcom -2008 tb/tb_riscv_multiciclo.vhd

# Executa as 4 baterias da Fase 3
vsim -c -gBATERIA=1 -gARQ_CODIGO=tests/01_r_addi/code.txt -gARQ_DADOS=tests/01_r_addi/data.txt work.tb_riscv_multiciclo -do "run -all; quit -f"
vsim -c -gBATERIA=2 -gARQ_CODIGO=tests/02_lw_sw/code.txt -gARQ_DADOS=tests/02_lw_sw/data.txt work.tb_riscv_multiciclo -do "run -all; quit -f"
vsim -c -gBATERIA=3 -gARQ_CODIGO=tests/03_branches/code.txt -gARQ_DADOS=tests/03_branches/data.txt work.tb_riscv_multiciclo -do "run -all; quit -f"
vsim -c -gBATERIA=4 -gARQ_CODIGO=tests/04_upper_jumps/code.txt -gARQ_DADOS=tests/04_upper_jumps/data.txt work.tb_riscv_multiciclo -do "run -all; quit -f"
vsim -c -gBATERIA=5 -gARQ_CODIGO=tests/05_grupo_imm/code.txt -gARQ_DADOS=tests/05_grupo_imm/data.txt work.tb_riscv_multiciclo -do "run -all; quit -f"
vsim -c -gBATERIA=6 -gARQ_CODIGO=tests/06_grupo_comp/code.txt -gARQ_DADOS=tests/06_grupo_comp/data.txt work.tb_riscv_multiciclo -do "run -all; quit -f"
vsim -c -gBATERIA=7 -gARQ_CODIGO=tests/07_grupo_shift/code.txt -gARQ_DADOS=tests/07_grupo_shift/data.txt work.tb_riscv_multiciclo -do "run -all; quit -f"
vsim -c -gBATERIA=8 -gARQ_CODIGO=tests/08_grupo_shift_imm/code.txt -gARQ_DADOS=tests/08_grupo_shift_imm/data.txt work.tb_riscv_multiciclo -do "run -all; quit -f"
vsim -c -gBATERIA=9 -gARQ_CODIGO=tests/09_grupo_branch/code.txt -gARQ_DADOS=tests/09_grupo_branch/data.txt work.tb_riscv_multiciclo -do "run -all; quit -f"
vsim -c -gBATERIA=10 -gARQ_CODIGO=tests/10_mestre/code.txt -gARQ_DADOS=tests/10_mestre/data.txt work.tb_riscv_multiciclo -do "run -all; quit -f"