# Pendências

## Situação em 2026-12-01

- **Feito:** as 31 instruções estão implementadas na branch `feat/grupos-shiftimm-branch`.
- **Validado:** as baterias 1 a 10 e os testes unitários passam no GHDL (Linux) e no Questa/ModelSim (Windows).
- **RARS:** baterias 8, 9 e 10 conferidas em 2026-12-03 no commit `8ce7bd5` do PR #7.

## Conferir as baterias 8, 9 e 10 no RARS

### Por que precisa

Os arquivos `code.txt` e `data.txt` das baterias 1 a 7 foram exportados do RARS. Os das baterias 8, 9 e 10 foram gerados por um montador em Python. A conferência abaixo compara esses arquivos e os valores esperados pelo testbench com os resultados do RARS.

### Preparação

1. Atualize o repositório e troque para a branch, ou para a `main` se o PR já tiver sido mergeado:
   ```bash
   git fetch origin
   git switch feat/grupos-shiftimm-branch
   ```
2. Abra o RARS. A versão 1.6 serve; o arquivo é `rars1_6.jar`, na página de releases do RARS no GitHub.
3. Em **Settings → Memory Configuration**, escolha **"Compact, Text at Address 0"** e clique em **Apply and Close**.
   - Sem essa configuração, os endereços saem diferentes e nada vai bater.

### Para cada pasta

As pastas são `tests/08_grupo_shift_imm`, `tests/09_grupo_branch` e `tests/10_mestre`.

1. **Montar:** abra o `prog.asm` da pasta e use **Run → Assemble** (F3).
2. **Conferir o código:**
   1. Use **File → Dump Memory**, escolha o segmento **`.text`** e o formato **Hexadecimal Text**, e salve fora do repositório.
   2. Compare o arquivo salvo com o `code.txt` da pasta. Os dois precisam ser iguais linha a linha:
      - 12 linhas na bateria 8;
      - 52 linhas na bateria 9;
      - 64 linhas na bateria 10.

   Uma forma de comparar, no terminal:
   ```bash
   diff -i --strip-trailing-cr dump.txt tests/10_mestre/code.txt
   ```
3. **Conferir os dados (só na bateria 10):** faça o mesmo dump com o segmento **`.data`**. As duas primeiras linhas precisam ser iguais às do `data.txt`, `0000000F` e `0000003F`.
   - O dump do RARS tem mais linhas, todas zeradas. Só as primeiras importam.
4. **Rodar:** use **Run → Go** (F5). O programa termina num laço infinito (`jal x0, ...`), então pare depois de 1 ou 2 segundos com **Run → Stop**.
5. **Conferir os registradores:** compare a aba **Registers** com a tabela abaixo. Na bateria 10, confira também a palavra no endereço `0x2008`, em **Data Segment**.

### Valores esperados

| Bateria | Valores esperados |
|---|---|
| 8 Shift Imm | x1=FF000000, x5=F0000000, x6=0FF00000, x7=FFF00000, x8=00000003, x9=80000000, x10=00000001, x11=FFFFFFFF, x12=FF000000, x13=FFFFFC00 |
| 9 Branch | x10 a x20 = 00000001, x21=00000005. Se algum valer `0x0EE`, aquele desvio foi para o lado errado. |
| 10 Mestre | ra=00000050, t0=FFFFFFFF, t1=000003E8, t2=FF000000, s0=0, s1=1, a0=4, a1=F0, a2=FFFFFF00, a3=7FF, s2=0, s3=1, s4=0, s5=1, s6=F0, s7=7FF, s8=70F, t3=0FF00000, t4=FFF00000, t5=F0000000, Mem[0x2008]=4E |

A bateria 10 é o `Teste.asm` do professor (que não está no repositório) com todos os blocos descomentados. O comentário original diz `sll t5 <= 0x0FF00000`, mas está errado: o valor certo é `0xF0000000`.

### Se algo divergir

- **`code.txt` ou `data.txt` diferente do dump do RARS:**
  1. Substitua o arquivo do repositório pelo dump do RARS.
  2. Rode de novo a bateria no ModelSim/Questa. Na raiz do repositório, `do sim/run.do` roda as 10 baterias.
  3. Faça o commit na branch e avise o grupo.
- **Registradores diferentes da tabela no RARS:** o problema está no `prog.asm` ou na tabela, e não no processador. Avise o João Filipe antes de mudar qualquer coisa.

### Evidências da execução

Execução pelo RARS 1.6 em RV32 com `mc CompactTextAtZero` e dumps em `HexText`. A comparação de `.text` foi feita palavra por palavra na ordem original. O RARS imprime hexadecimal em minúsculas e os arquivos do repositório usam maiúsculas.

| Bateria | Dump `.text` | Estado observado no RARS |
|---|---|---|
| 8 Shift Imm | 12 de 12 palavras iguais | `x1=FF000000`, `x5=F0000000`, `x6=0FF00000`, `x7=FFF00000`, `x8=00000003`, `x9=80000000`, `x10=00000001`, `x11=FFFFFFFF`, `x12=FF000000`, `x13=FFFFFC00` |
| 9 Branch | 52 de 52 palavras iguais | `x10–x20=00000001`, `x21=00000005` |
| 10 Mestre | 64 de 64 palavras iguais | `x1=00000050`, `x5=FFFFFFFF`, `x6=000003E8`, `x7=FF000000`, `x8=00000000`, `x9=00000001`, `x10=00000004`, `x11=000000F0`, `x12=FFFFFF00`, `x13=000007FF`, `x18=00000000`, `x19=00000001`, `x20=00000000`, `x21=00000001`, `x22=000000F0`, `x23=000007FF`, `x24=0000070F`, `x28=0FF00000`, `x29=FFF00000`, `x30=F0000000`, `Mem[0x2008]=0000004E` |

O dump inicial de `.data` da bateria 10 começou com `0000000F` e `0000003F`, iguais ao `data.txt`. As outras 1.022 palavras do dump eram zero. As simulações terminaram nos limites de 200, 500 e 1.000 passos, respectivamente, por causa do laço final de cada programa.

Para reproduzir pelo terminal, a partir da raiz do repositório, use o caminho do JAR no lugar de `rars1_6.jar`:

```sh
java -jar rars1_6.jar nc a ae1 mc CompactTextAtZero dump .text HexText b8-text.txt tests/08_grupo_shift_imm/prog.asm
java -jar rars1_6.jar nc a ae1 mc CompactTextAtZero dump .text HexText b9-text.txt tests/09_grupo_branch/prog.asm
java -jar rars1_6.jar nc a ae1 mc CompactTextAtZero dump .text HexText b10-text.txt dump .data HexText b10-data.txt tests/10_mestre/prog.asm

java -jar rars1_6.jar nc ae1 se2 mc CompactTextAtZero 200 x1 x5 x6 x7 x8 x9 x10 x11 x12 x13 tests/08_grupo_shift_imm/prog.asm
java -jar rars1_6.jar nc ae1 se2 mc CompactTextAtZero 500 x10 x11 x12 x13 x14 x15 x16 x17 x18 x19 x20 x21 tests/09_grupo_branch/prog.asm
java -jar rars1_6.jar nc ae1 se2 mc CompactTextAtZero 1000 x1 x5 x6 x7 x8 x9 x10 x11 x12 x13 x18 x19 x20 x21 x22 x23 x24 x28 x29 x30 0x2008-0x2008 tests/10_mestre/prog.asm
```

- [x] Bateria 8 com `code.txt` igual e registradores conferidos.
- [x] Bateria 9 com `code.txt` igual e registradores conferidos.
- [x] Bateria 10 com `code.txt`, `data.txt`, registradores e `Mem[0x2008]` conferidos.

## Outras pendências

- [ ] Capturar as waveforms para o relatório. Os scripts estão na seção 4 de [validacao_final.md](validacao_final.md).
- [ ] Revisão do PR pelo João Borges, porque o PR mexe no `controle_ula` e no `top_level`.
- [ ] Marcar as tarefas 5.1 e 5.2 em `openspec/changes/controle-fsm/tasks.md` e arquivar com `/opsx:archive controle-fsm`.
