## Purpose

Define o comportamento da unidade de controle (FSM multiciclo) do processador RISC-V: quais sinais de controle são gerados a cada ciclo e quantos ciclos cada instrução consome, a partir do opcode da instrução em execução.

## ADDED Requirements

### Requirement: Interface do controle
O módulo Controle SHALL receber `clk`, `reset` e `opcode[6:0]` (IR[6:0]) e SHALL gerar os sinais `EscrevePCCond`, `EscrevePC`, `IouD`, `EscreveMem`, `LeMem`, `EscreveIR`, `OrigPC`, `ALUOp[2:0]`, `OrigAULA`, `OrigBULA`, `EscrevePCB`, `EscreveReg` e `Mem2Reg`, com `ALUOp` codificado conforme `pkg_riscv`.

#### Scenario: Reset
- **WHEN** `reset` é ativado
- **THEN** a FSM vai para o estado de busca (fetch) e todos os sinais de escrita (`EscreveMem`, `EscreveReg`, `EscrevePC`, `EscrevePCCond`, `EscreveIR`, `EscrevePCB`) ficam inativos até o primeiro ciclo de fetch

### Requirement: Busca de instrução
Em todo início de instrução a FSM SHALL ler a memória no endereço do PC (`IouD` = PC), escrever o IR, calcular PC+4 (ULA em ADD com PC e constante 4) e escrever o resultado no PC, guardando o PC anterior em PCback.

#### Scenario: Fetch
- **WHEN** a FSM está no estado de busca
- **THEN** `LeMem`, `EscreveIR`, `EscrevePC` e `EscrevePCB` estão ativos, `ALUOp` = ADD, `OrigAULA` seleciona PC, `OrigBULA` seleciona a constante 4 e `OrigPC` seleciona o resultado direto da ULA

### Requirement: Decodificação
No segundo ciclo a FSM SHALL calcular o alvo PCback + deslocamento de branch/jal em SaidaULA, sem escrever em nenhum registrador de estado visível ao programa.

#### Scenario: Decode
- **WHEN** a FSM está no estado de decodificação
- **THEN** `ALUOp` = ADD, `OrigAULA` seleciona PCback, `OrigBULA` seleciona imediato deslocado e `EscreveReg`, `EscreveMem`, `EscrevePC` e `EscrevePCCond` estão inativos

### Requirement: Ciclos por instrução
A FSM SHALL executar cada instrução em número fixo de ciclos: 3 para BEQ/BNE e JAL; 4 para tipo-R, tipo-I ALU, SW, LUI, AUIPC e JALR; 5 para LW.

#### Scenario: LW
- **WHEN** o opcode é LW (`0000011`)
- **THEN** a FSM percorre busca, decodificação, cálculo de endereço (ADD A+imm), leitura de memória com `IouD` = SaidaULA e escrita no registrador com `Mem2Reg` = MDR, e retorna à busca

#### Scenario: SW
- **WHEN** o opcode é SW (`0100011`)
- **THEN** a FSM percorre busca, decodificação, cálculo de endereço e escrita de memória (`EscreveMem` ativo, `IouD` = SaidaULA) em 4 ciclos, sem ativar `EscreveReg`

#### Scenario: Tipo-R
- **WHEN** o opcode é `0110011`
- **THEN** a execução usa `ALUOp` = R com `OrigAULA` = A e `OrigBULA` = B, e a escrita no registrador usa `Mem2Reg` = SaidaULA

#### Scenario: Tipo-I ALU
- **WHEN** o opcode é `0010011`
- **THEN** a execução usa `ALUOp` = I com `OrigAULA` = A e `OrigBULA` = imediato, e a escrita usa `Mem2Reg` = SaidaULA

#### Scenario: Branch
- **WHEN** o opcode é `1100011`
- **THEN** no terceiro ciclo `ALUOp` = SUB com `OrigAULA` = A e `OrigBULA` = B, `EscrevePCCond` ativo e `OrigPC` seleciona SaidaULA, e a FSM retorna à busca

#### Scenario: JAL
- **WHEN** o opcode é `1101111`
- **THEN** no terceiro ciclo `EscreveReg` com `Mem2Reg` = PC (PC+4) e `EscrevePC` com `OrigPC` = SaidaULA estão ativos

#### Scenario: JALR
- **WHEN** o opcode é `1100111`
- **THEN** no terceiro ciclo a ULA soma A + imediato (ADD), e no quarto `EscreveReg` com `Mem2Reg` = PC e `EscrevePC` com `OrigPC` = SaidaULA estão ativos

#### Scenario: LUI
- **WHEN** o opcode é `0110111`
- **THEN** a execução usa `ALUOp` = LUI (passa B) com `OrigBULA` = imediato e a escrita usa `Mem2Reg` = SaidaULA

#### Scenario: AUIPC
- **WHEN** o opcode é `0010111`
- **THEN** a execução usa `ALUOp` = ADD com `OrigAULA` = PCback e `OrigBULA` = imediato, e a escrita usa `Mem2Reg` = SaidaULA

### Requirement: Instruções adicionais sem novos estados
As instruções adicionais dos grupos Imm, Comp, Shift e Shift Immediate SHALL ser atendidas pelos mesmos estados de tipo-R e tipo-I, de modo que a escolha da operação fique inteiramente a cargo do Controle_ULA via `funct3` e `IR(30)`.

#### Scenario: SLTIU
- **WHEN** o opcode é `0010011`
- **THEN** o Controle gera a mesma sequência de sinais de ADDI, independentemente do `funct3`

### Requirement: Opcode desconhecido
Quando o opcode decodificado não corresponder a nenhuma instrução suportada, a FSM SHALL retornar ao estado de busca sem ativar nenhum sinal de escrita (registrador, memória ou PC) durante a decodificação.

#### Scenario: Opcode inválido
- **WHEN** o opcode é `1111111`
- **THEN** a FSM volta à busca no ciclo seguinte e `EscreveReg`, `EscreveMem`, `EscrevePC` e `EscrevePCCond` permanecem inativos
