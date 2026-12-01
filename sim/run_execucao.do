# Execute no Transcript do ModelSim a partir da pasta raiz do repo:
# do sim/run_execucao.do

if {[file exists work]} {
    vdel -lib work -all
}
vlib work

vcom -2008 rtl/pkg_riscv.vhd
vcom -2008 rtl/execucao/imm_gen.vhd
vcom -2008 rtl/execucao/controle_ula.vhd
vcom -2008 rtl/execucao/ula.vhd
vcom -2008 tb/tb_execucao.vhd

vsim work.tb_execucao
add wave -r /*
run 500 ns