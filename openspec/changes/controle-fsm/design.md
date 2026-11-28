## Context

Ver proposal.md. A Figura 1 do enunciado define um datapath de PC único com registradores IR, MDR, A, B, SaidaULA e PCback (guarda o PC da instrução atual, já que o PC vira PC+4 no fetch). O Controle recebe apenas `IR[6:0]`. `pkg_riscv` já define `ALUOp` (ADD, SUB, R, I, LUI).

Contrato com o Datapath/Top-Level/ImmGen confirmado pelo João Borges (decisões 4 a 7). O único ponto de escolha nossa era a ordem de OrigAULA (decisão 4).

## Goals / Non-Goals

**Goals:**
- FSM Moore, uma instrução = sequência fixa de estados.
- Mesmos estados atendem as 24 instruções (adicionais só alteram ULA/Controle_ULA).

**Non-Goals:**
- Decodificar `funct3`/`funct7` (Controle_ULA) ou decidir BEQ/BNE no Controle.
- Exceções, interrupções, instruções fora das 24.

## Decisions

**1. FSM Moore com decode a partir de IR[6:0].** Saídas dependem só do estado. Alternativa Mealy descartada: não economiza ciclos e dificulta o diagrama do relatório.

**2. Alvo de branch/JAL calculado no decode** (`SaidaULA <= PCback + imm<<1`). Economiza um ciclo em BEQ/BNE/JAL (3 ciclos) e segue o livro-texto. O cálculo é feito em toda instrução, sem efeito colateral.

**3. Estados:**

```
 S0 Fetch --> S1 Decode --+--> S2 MemAddr --+--> S3 LW-mem --> S4 LW-wb --> S0
                          |                 +--> S5 SW-mem --> S0
                          +--> S6 R-exec  ----+
                          +--> S8 I-exec  ----+--> S7 Write rd (Mem2Reg=ULA) --> S0
                          +--> S11 LUI    ----+
                          +--> S12 AUIPC  ----+
                          +--> S13 JALR-exec --> S14 JALR-wb --> S0
                          +--> S9 Branch --> S0
                          +--> S10 JAL --> S0
```

LUI e AUIPC ficam em estados separados porque, numa FSM Moore, usam `ALUOp` (LUI vs ADD) e `OrigAULA` (don't care vs PCback) diferentes. Diagrama Mermaid e tabela completa de sinais em `docs/fsm_controle.md`.

**4. Valores dos muxes (confirmado; fiel à Figura 1):** OrigAULA (00=PC, 01=A, 10=PCback); OrigBULA (00=B, 01=4, 10=imm, 11=imm<<1); Mem2Reg (00=SaidaULA, 01=MDR, 10=PC); OrigPC (0=ULA direta, 1=SaidaULA); IouD (0=PC, 1=SaidaULA). Serão constantes nomeadas em `pkg_riscv`. A ordem de OrigAULA (A em 01, PCback em 10) segue a Figura 1, invertendo a leitura inicial desta proposta (PCback em 01); o João Borges aceitou qualquer ordem desde que fixada no pacote.

**5. BNE (confirmado):** Controle emite só `EscrevePCCond` para BEQ e BNE (mesmo opcode, mesmo `ALUOP_SUB`). O Top-Level faz `pc_en <= EscrevePC or (EscrevePCCond and (zero xor ir(12)))`.

**6. ImmGen (confirmado):** entrega B (12 bits) e J (20 bits) apenas estendidos em sinal, sem o bit 0 implícito. O `<<1` do Top-Level alimenta OrigBULA=11, usado só em BEQ, BNE, JAL (e no decode, onde o valor é descartado exceto em branch/JAL). OrigBULA=10 (imm direto) é usado em ADDI/ORI/ANDI/XORI/SLTI/SLTIU, LW, SW, JALR, LUI e AUIPC (tipo-U montado como IR[31:12] & x"000").

**7. LUI (confirmado):** `ALUOp = ALUOP_LUI` (ALU_PASSB), `OrigBULA = 10`, `OrigAULA = 00` (don't care), escrita via o mesmo estado S7 (`Mem2Reg = 00`).

**JAL/JALR:** `EscreveReg` (`Mem2Reg = 10`) e `EscrevePC` (`OrigPC = 1`) ficam ativos no mesmo estado; ambos são síncronos, então rd captura PC+4 (PC antigo, escrito no fetch) enquanto PC recebe o alvo.

**8. Opcode desconhecido:** volta ao S0 sem escrever nada.

## Risks / Trade-offs

- Ordem dos muxes divergir do Datapath → constantes nomeadas e validação na integração (Fase 3).
- Cálculo do alvo no decode usa a ULA em toda instrução; aceitável pois S1 não tem outra função.
- BNE fora do Controle espalha a lógica de branch → documentar o contrato.
