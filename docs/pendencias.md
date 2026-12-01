# Pendências

## Situação em 2026-12-01

- **Feito:** as 31 instruções estão implementadas na branch `feat/grupos-shiftimm-branch`.
- **Validado:** as baterias 1 a 10 e os testes unitários passam no GHDL (Linux) e no Questa/ModelSim (Windows).
- **Falta:** só a conferência das baterias 8, 9 e 10 no RARS, descrita abaixo.

## Conferir as baterias 8, 9 e 10 no RARS

**Responsável:** _(colocar o nome)_

### Por que precisa

Os arquivos `code.txt` e `data.txt` das baterias 1 a 7 foram exportados do RARS. Os das baterias 8, 9 e 10 foram gerados por um montador próprio, em Python. Esse montador reproduz byte a byte os dumps do RARS das baterias 1 a 7, mas falta confirmar no RARS que as baterias novas também estão certas. É essa conferência que dá validade ao "PASSOU" do simulador.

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
   diff --strip-trailing-cr dump.txt tests/10_mestre/code.txt && echo IGUAIS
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

### Quando terminar

Marque abaixo e avise o grupo.

- [ ] Bateria 8: `code.txt` igual e registradores conferidos
- [ ] Bateria 9: `code.txt` igual e registradores conferidos
- [ ] Bateria 10: `code.txt` e `data.txt` iguais, registradores e Mem[0x2008] conferidos

## Outras pendências

- [ ] Capturar as waveforms para o relatório. Os scripts estão na seção 4 de [validacao_final.md](validacao_final.md).
- [ ] Revisão do PR pelo João Borges, porque o PR mexe no `controle_ula` e no `top_level`.
- [ ] Marcar as tarefas 5.1 e 5.2 em `openspec/changes/controle-fsm/tasks.md` e arquivar com `/opsx:archive controle-fsm`.
