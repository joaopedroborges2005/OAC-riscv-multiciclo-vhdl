# FSM do Controle (RISC-V multiciclo)

Máquina de Moore implementada em `rtl/controle/controle.vhd`. A entrada é `opcode = IR[6:0]`, e as saídas dependem apenas do estado. Com `reset = '1'`, a FSM vai para S0 e todos os sinais de escrita ficam em `'0'`.

## Diagrama de estados

```mermaid
stateDiagram-v2
    [*] --> S0
    S0: S0 Fetch
    S1: S1 Decode
    S2: S2 MemAddr
    S3: S3 LW Mem
    S4: S4 LW WB
    S5: S5 SW Mem
    S6: S6 R Exec
    S7: S7 ULA WB
    S8: S8 I Exec
    S9: S9 Branch
    S10: S10 JAL
    S11: S11 LUI Exec
    S12: S12 AUIPC Exec
    S13: S13 JALR Exec
    S14: S14 JALR WB

    S0 --> S1
    S1 --> S2: LW / SW
    S1 --> S6: tipo-R
    S1 --> S8: tipo-I
    S1 --> S9: BEQ / BNE
    S1 --> S10: JAL
    S1 --> S11: LUI
    S1 --> S12: AUIPC
    S1 --> S13: JALR
    S1 --> S0: opcode desconhecido
    S2 --> S3: LW
    S2 --> S5: SW
    S3 --> S4
    S4 --> S0
    S5 --> S0
    S6 --> S7
    S8 --> S7
    S11 --> S7
    S12 --> S7
    S7 --> S0
    S9 --> S0
    S10 --> S0
    S13 --> S14
    S14 --> S0
```

## Ciclos por instrução

| Instrução | Estados | Ciclos |
|---|---|---|
| BEQ, BNE, BLT, BGE, BLTU, BGEU | S0, S1, S9 | 3 |
| JAL | S0, S1, S10 | 3 |
| Tipo-R (ADD, SUB, AND, OR, XOR, SLT, SLTU, SLL, SRL, SRA) | S0, S1, S6, S7 | 4 |
| Tipo-I (ADDI, ORI, ANDI, XORI, SLTI, SLTIU, SLLI, SRLI, SRAI) | S0, S1, S8, S7 | 4 |
| LUI | S0, S1, S11, S7 | 4 |
| AUIPC | S0, S1, S12, S7 | 4 |
| SW | S0, S1, S2, S5 | 4 |
| JALR | S0, S1, S13, S14 | 4 |
| LW | S0, S1, S2, S3, S4 | 5 |

## Sinais por estado

Valores dos muxes conforme `pkg_riscv`:

- **OrigAULA:** 00 = PC, 01 = A, 10 = PCback.
- **OrigBULA:** 00 = B, 01 = 4, 10 = imm, 11 = imm<<1.
- **Mem2Reg:** 00 = SaidaULA, 01 = MDR, 10 = PC.
- **OrigPC:** 0 = ULA, 1 = SaidaULA.
- **IouD:** 0 = PC, 1 = SaidaULA.

Um `-` indica o valor padrão. Ele não tem efeito porque nenhum sinal de escrita que dependa dele está ativo.

| Estado | LeMem | EscIR | IouD | EscMem | EscPC | EscPCCond | OrigPC | EscPCB | EscReg | Mem2Reg | OrigAULA | OrigBULA | ALUOp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| S0 Fetch | 1 | 1 | 0 | 0 | 1 | 0 | 0 | 1 | 0 | - | 00 PC | 01 4 | ADD |
| S1 Decode | 0 | 0 | - | 0 | 0 | 0 | - | 0 | 0 | - | 10 PCback | 11 imm<<1 | ADD |
| S2 MemAddr | 0 | 0 | - | 0 | 0 | 0 | - | 0 | 0 | - | 01 A | 10 imm | ADD |
| S3 LW Mem | 1 | 0 | 1 | 0 | 0 | 0 | - | 0 | 0 | - | 01 A | 10 imm | ADD |
| S4 LW WB | 0 | 0 | - | 0 | 0 | 0 | - | 0 | 1 | 01 MDR | - | - | - |
| S5 SW Mem | 0 | 0 | 1 | 1 | 0 | 0 | - | 0 | 0 | - | 01 A | 10 imm | ADD |
| S6 R Exec | 0 | 0 | - | 0 | 0 | 0 | - | 0 | 0 | - | 01 A | 00 B | R |
| S7 ULA WB | 0 | 0 | - | 0 | 0 | 0 | - | 0 | 1 | 00 ULA | - | - | - |
| S8 I Exec | 0 | 0 | - | 0 | 0 | 0 | - | 0 | 0 | - | 01 A | 10 imm | I |
| S9 Branch | 0 | 0 | - | 0 | 0 | 1 | 1 | 0 | 0 | - | 01 A | 00 B | SUB |
| S10 JAL | 0 | 0 | - | 0 | 1 | 0 | 1 | 0 | 1 | 10 PC | - | - | - |
| S11 LUI Exec | 0 | 0 | - | 0 | 0 | 0 | - | 0 | 0 | - | 00 (dc) | 10 imm | LUI |
| S12 AUIPC Exec | 0 | 0 | - | 0 | 0 | 0 | - | 0 | 0 | - | 10 PCback | 10 imm | ADD |
| S13 JALR Exec | 0 | 0 | - | 0 | 0 | 0 | - | 0 | 0 | - | 01 A | 10 imm | ADD |
| S14 JALR WB | 0 | 0 | - | 0 | 1 | 0 | 1 | 0 | 1 | 10 PC | - | - | - |

## Premissas sobre o Datapath

- **Registradores sempre escritos.** A, B, MDR e SaidaULA são escritos em todo ciclo, sem enable, como na Figura 1.
- **S3 e S5 repetem o cálculo de endereço.** Assim a SaidaULA continua estável enquanto a memória é acessada.
- **JAL e JALR escrevem rd e PC no mesmo estado.** Na mesma borda, `rd` captura o PC atual, que vale PC+4 desde o fetch, e o PC recebe o alvo.
- **O alvo de BEQ, BNE e JAL é calculado em S1.** Em S9 e S10, `OrigPC = 1` usa a SaidaULA calculada em S1. A SaidaULA nova só é capturada na mesma borda em que o PC é escrito.
- **Todos os branches são decididos no Top-Level.** O Controle usa o mesmo estado S9 para BEQ, BNE, BLT, BGE, BLTU e BGEU.
  - **Operação da ULA:** o `Controle_ULA` escolhe pelo `funct3`: SUB para BEQ/BNE, SLT para BLT/BGE e SLTU para BLTU/BGEU.
  - **Decisão:** `pc_en <= EscrevePC or (EscrevePCCond and (zero xor ir(12) xor ir(14)))`.
