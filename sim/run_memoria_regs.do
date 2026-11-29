# Execute no Transcript do ModelSim a partir da raiz do repositorio:
# do sim/run_memoria_regs.do

if {[file exists work]} {
    vdel -lib work -all
}
vlib work

vcom -2008 rtl/memoria_regs/reg32.vhd
vcom -2008 rtl/memoria_regs/mux2_32.vhd
vcom -2008 rtl/memoria_regs/mux3_32.vhd
vcom -2008 rtl/memoria_regs/mux4_32.vhd
vcom -2008 rtl/memoria_regs/banco_registradores.vhd
vcom -2008 rtl/memoria_regs/memoria.vhd
vcom -2008 tb/tb_memoria_regs.vhd

vsim work.tb_memoria_regs
add wave -r /*
run -all
