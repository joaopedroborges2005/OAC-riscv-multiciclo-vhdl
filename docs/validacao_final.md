# Retomada: validação final no ModelSim e no RARS

Este arquivo serve para continuar a validação em outra máquina, como o Windows com ModelSim e RARS, sem o histórico da conversa. Se você é o Claude Code lendo isto, leia também o `CLAUDE.md` da pasta acima do repositório, se ele existir, além do `README.md` e de `docs/fsm_controle.md`.

## Estado atual (2026-12-01)

- **Escopo:** o processador implementa as 31 instruções do enunciado.
  - **Básicas (15):** LW, SW, ADD, ADDI, SUB, AND, OR, XOR, SLT, JAL, JALR, AUIPC, LUI, BEQ e BNE.
  - **Imm:** ORI, ANDI e XORI.
  - **Comp:** SLTI, SLTU e SLTIU.
  - **Shift:** SLL, SRL e SRA.
  - **Shift Imm:** SLLI, SRLI e SRAI.
  - **Branch:** BLT, BGE, BLTU e BGEU.
- **Onde está:**
  - A `main` tem tudo até o grupo Comp/Shift, PR #6.
  - A branch **`feat/grupos-shiftimm-branch`** acrescenta Shift Imm, Branch e as baterias 8 a 10. Ela ainda precisa de push e de PR, que o João Borges deve revisar porque mexe no `controle_ula` e no `top_level`.
- **Validado no GHDL 4.1 (Linux) e no Questa FSE 25.1 (Windows):** as baterias 1 a 10 e os testes unitários `tb_controle`, `tb_execucao` e `tb_memoria_regs` passam nos dois.
- **Validado no RARS 1.6 em 2026-12-03.** Os dumps das baterias 8, 9 e 10 e os valores esperados pelo testbench foram conferidos no commit `8ce7bd5` do PR #7. [Evidências e comandos de reprodução](pendencias.md#evidências-da-execução).

## Checklist

### 1. Atualizar o repositório

```bash
git fetch origin
git switch feat/grupos-shiftimm-branch   # ou main, se o PR ja tiver sido mergeado
```

### 2. Rodar tudo no ModelSim

Mude o diretório para a raiz do repositório (`File -> Change Directory`) e, no Transcript, rode:

```tcl
do sim/run_controle.do
do sim/run_execucao.do
do sim/run_memoria_regs.do
do sim/run.do
```

**O que esperar:**
- **Testes unitários:** cada um imprime `TODOS OS TESTES PASSARAM`.
- **`run.do`:** imprime `BATERIA N (...): PASSOU!` para N de 1 a 10.

**Atenção ao `run.do`:** cada bateria roda com `vsim -c ... -do "run -all; quit -f"`. Na interface gráfica, o `quit -f` pode fechar o ModelSim depois da primeira bateria. Se isso acontecer, troque `quit -f` por `quit -sim` nas linhas do `run.do`, ou rode as baterias uma por uma, como na seção 4.

**Avisos inofensivos:**
- `NUMERIC_STD.TO_INTEGER: metavalue detected` em 0 ns. Vem da leitura da memória antes do reset.
- `memoria: nao foi possivel abrir tests/...` durante a compilação. Vem dos valores padrão dos generics, e cada `vsim` passa os arquivos certos.

### 3. Conferir as baterias 8, 9 e 10 no RARS

No RARS, escolha **Settings → Memory Configuration → "Compact, Text at Address 0"**. Depois, para cada pasta `tests/08_grupo_shift_imm`, `tests/09_grupo_branch` e `tests/10_mestre`:

1. Abra o `prog.asm` e monte com **Run → Assemble**.
2. Exporte o código com **File → Dump Memory**, escolhendo o segmento `.text` e o formato **Hexadecimal Text**.
3. Compare o arquivo exportado com o `code.txt` da pasta, linha a linha, ignorando maiúsculas e minúsculas no hexadecimal.
4. Rode o programa e compare os registradores com a tabela abaixo. O programa termina num laço `jal x0, ...`, então pare a execução depois de alguns segundos.

Se algum `code.txt` divergir, substitua-o pelo dump do RARS e rode a bateria de novo no ModelSim.

**Valores esperados:** são os mesmos que o `tb/tb_riscv_multiciclo.vhd` confere.

| Bateria | Registradores |
|---|---|
| 8 Shift Imm | x1=FF000000, x5=F0000000, x6=0FF00000, x7=FFF00000, x8=00000003, x9=80000000, x10=00000001, x11=FFFFFFFF, x12=FF000000, x13=FFFFFC00 |
| 9 Branch | x10 a x20 = 00000001 (0x0EE indica desvio errado), x21=00000005 |
| 10 Mestre | ra=00000050, t0=FFFFFFFF, t1=000003E8, t2=FF000000, s0=0, s1=1, a0=4, a1=F0, a2=FFFFFF00, a3=7FF, s2=0, s3=1, s4=0, s5=1, s6=F0, s7=7FF, s8=70F, t3=0FF00000, t4=FFF00000, t5=F0000000, Mem[0x2008]=4E |

A bateria 10 é o `referencias/Teste.asm` do professor com todos os blocos descomentados e um `jal x0, FOI` no fim. O comentário original `sll t5 <= 0x0FF00000` está errado: o valor certo é `0xF0000000`.

### 4. Capturar waveforms para o relatório

Cada captura tem um script pronto. Ele compila tudo, abre a bateria com os sinais certos e dá zoom no trecho de interesse:

| Captura | Comando | Trecho |
|---|---|---|
| FSM | `do sim/run_controle.do` | toda a simulação |
| Branch tomado e não tomado | `do sim/wave_branch.do` | 180 a 400 ns: BLT tomado em 0x14, BLT não tomado em 0x24 |
| JAL e JALR | `do sim/wave_jal_jalr.do` | 140 a 290 ns: JAL em 0x0C, JALR em 0x18, JAL x0 em 0x10 |
| LW e SW | `do sim/wave_lw_sw.do` | 60 a 300 ns: LW, LW, ADD, SW em 0x2008, LW |
| Teste mestre | `do sim/wave_mestre.do` | últimos 300 ns, com os registradores finais |

Para abrir outra bateria manualmente:

```tcl
vsim -gBATERIA=10 -gARQ_CODIGO=tests/10_mestre/code.txt -gARQ_DADOS=tests/10_mestre/data.txt work.tb_riscv_multiciclo
add wave -r /*
run -all
```

**Capturas sugeridas:**
- **FSM:** o `do sim/run_controle.do` já monta as ondas, incluindo `estado`. Use-a para mostrar a sequência de estados de LW (5 ciclos), tipo-R (4) e BEQ (3).
- **Um branch tomado e um não tomado:** sinais `pc`, `ir`, `zero`, `EscrevePCCond` e `pc_en`, na bateria 9.
- **JAL e JALR:** gravação de `rd` com PC+4 e salto, na bateria 4.
- **LW e SW em 0x2000:** na bateria 2.
- **Teste mestre:** o fim da execução, com o PC parado no laço final.

### 5. Fechar

- **Divergências:** se alguma for corrigida, faça o commit na branch e avise o grupo.
- **OpenSpec:** marque as tarefas 5.1 e 5.2 em `openspec/changes/controle-fsm/tasks.md`. A 5.1 é a validação das básicas no ModelSim comparada com o RARS. A 5.2 é a seção Controle (FSM) do relatório, com o diagrama e a tabela de `docs/fsm_controle.md` e as waveforms.
- **Arquivamento:** depois arquive o change com `/opsx:archive controle-fsm`.

## Contratos importantes (para quem for depurar)

- **Muxes:** as constantes estão em `rtl/pkg_riscv.vhd`.
  - `OrigAULA`: 00=PC, 01=A, 10=PCback.
  - `OrigBULA`: 00=B, 01=4, 10=imm, 11=imm<<1.
  - `Mem2Reg`: 00=SaidaULA, 01=MDR, 10=PC.
  - `OrigPC`: 0=ULA, 1=SaidaULA.
  - `IouD`: 0=PC, 1=SaidaULA.
- **Branch:** o Controle ativa `EscrevePCCond` no estado S9. O `controle_ula` usa SUB para BEQ/BNE, SLT para BLT/BGE e SLTU para BLTU/BGEU. O `top_level` decide com `pc_en <= EscrevePC or (EscrevePCCond and (zero xor ir(12) xor ir(14)))`.
- **ImmGen:** os tipos B e J saem sem o bit 0, e o `<<1` é feito no `top_level`.
- **`IR[30]` no `controle_ula`:** é lido só em tipo-R e em SRLI/SRAI. Nas outras tipo-I ele é bit do imediato.
