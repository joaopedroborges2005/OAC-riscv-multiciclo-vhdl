# Teste unitario do Controle (FSM).
# Execute no Transcript do ModelSim a partir da pasta raiz do repo:
# do sim/run_controle.do

if {[file exists work]} {
    vdel -lib work -all
}
vlib work

vcom -2008 rtl/pkg_riscv.vhd
vcom -2008 rtl/controle/controle.vhd
vcom -2008 tb/tb_controle.vhd

vsim work.tb_controle
add wave -divider Entradas
add wave clk reset opcode
add wave -divider Estado
add wave /tb_controle/dut/estado
add wave -divider Saidas
add wave EscrevePCCond EscrevePC IouD EscreveMem LeMem EscreveIR OrigPC
add wave -radix binary ALUOp OrigAULA OrigBULA Mem2Reg
add wave EscrevePCB EscreveReg
run -all
