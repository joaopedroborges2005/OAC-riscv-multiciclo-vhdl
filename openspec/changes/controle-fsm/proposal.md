## Why

O processador RISC-V multiciclo precisa de uma unidade de controle (FSM) que gere os sinais da Figura 1 do enunciado a partir do opcode `[6:0]`. Sem ela não há integração (Fase 3 do plano), e os demais módulos (ULA, ImmGen, Memória, Banco de Registradores) não podem ser validados no fluxo completo. O contrato com o Datapath (ordem dos multiplexadores, BNE no Top-Level via `funct3`, imediatos B/J sem `<<1` no ImmGen e LUI via PASSB) foi confirmado pelo João Borges em 2026-11-28.

## What Changes

- Novo módulo `Controle` (`rtl/controle/controle.vhd`): FSM Moore com entrada `clk`, `reset`, `opcode[6:0]` e saídas `EscrevePCCond`, `EscrevePC`, `IouD`, `EscreveMem`, `LeMem`, `EscreveIR`, `OrigPC`, `ALUOp[2:0]`, `OrigAULA`, `OrigBULA`, `EscrevePCB`, `EscreveReg`, `Mem2Reg`.
- Suporte às 15 instruções básicas (LW, SW, ADD, ADDI, SUB, AND, OR, XOR, SLT, JAL, JALR, AUIPC, LUI, BEQ, BNE) e aos fluxos tipo-R e tipo-I das 9 adicionais (nenhum estado novo é necessário).
- Diagrama de estados da FSM (para o relatório) e testbench unitário do Controle com a sequência de sinais por opcode.
- Codificação dos sinais dos multiplexadores em constantes no `pkg_riscv`, na ordem fechada com o João Borges (OrigAULA: 00=PC, 01=A, 10=PCback, fiel à Figura 1).

## Capabilities

### New Capabilities
- `controle-fsm`: unidade de controle multiciclo — estados, sinais de controle por estado, ciclos por instrução e tratamento de opcode desconhecido.

### Modified Capabilities
<!-- Nenhuma: ainda não há specs em openspec/specs/. -->

## Impact

- Código: `rtl/controle/controle.vhd` (novo), possíveis constantes novas em `rtl/pkg_riscv.vhd`, `tb/` (testbench do controle), `sim/run.do` (descomentar `vcom` do controle).
- Dependências: contrato do Datapath já fechado com João Borges (ver design.md, decisões 4 a 7); a Marina precisa montar os muxes na mesma ordem e a integração do Top-Level é do João Borges.
- Branch prevista: `feat/controle-fsm`.
