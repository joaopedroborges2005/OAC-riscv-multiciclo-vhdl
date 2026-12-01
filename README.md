# Processador RISC-V Multiciclo em VHDL

Projeto da disciplina de **Arquitetura e Organização de Computadores (OAC)**: implementação estrutural e comportamental em VHDL de um processador **RISC-V (RV32I) multiciclo de 32 bits**, validado no **ModelSim** e no **EDA Playground (GHDL)** com programas montados no **RARS**.


## Especificações da Arquitetura

- **Memória unificada:** 4096 palavras de 32 bits, indexada por `endereco(13 downto 2)`. Leitura **combinacional** e escrita **síncrona** (`EscreveMem = '1'`).
- **Mapeamento (RARS — *Compact, Text at Address 0*):** código carregado em `0x0000` (palavra `0`) e dados em `0x2000` (palavra `2048`).
- **Banco de registradores:** 32×32 bits, leitura combinacional, escrita síncrona e registrador `x0` permanentemente fixo em `0`.
- **Controle e Datapath:** FSM Moore de 15 estados (`controle.vhd`), `reset` assíncrono ativo em nível alto (`'1'`), lógica de desvio no `top_level` (`EscrevePC or (EscrevePCCond and (zero xor ir(12) xor ir(14)))`, com a ULA fazendo `SUB` para `BEQ`/`BNE`, `SLT` para `BLT`/`BGE` e `SLTU` para `BLTU`/`BGEU`) e deslocamento `<< 1` dedicado para imediatos dos tipos `B` e `J`.



## Como Simular

### ModelSim (Recomendado)

1. Abra o ModelSim e altere o diretório de trabalho para a pasta raiz do repositório (`File -> Change Directory`).
2. Para compilar todo o processador e rodar todas as **baterias integradas** no console **Transcript**:

```tcl
do sim/run.do
```

3. Para rodar os **testes unitários** de cada subsistema isoladamente:

```tcl
do sim/run_controle.do       # Unidade de Controle (FSM)
do sim/run_execucao.do       # ImmGen, Controle_ULA e ULA
do sim/run_memoria_regs.do   # Memória, Banco de Registradores, reg32 e Muxes
```

### EDA Playground (GHDL)

1. Em **Languages & Libraries**, selecione `VHDL` e defina **Top entity** como `tb_riscv_multiciclo`.
2. Em **Tools & Simulators**, selecione `GHDL` e preencha **Import Options** e **Make Options** com:

```text
-fsynopsys
```

3. Cole os arquivos de `rtl/` na aba `design.vhd` (começando por `pkg_riscv.vhd` e terminando em `top_level.vhd`) e `tb/tb_riscv_multiciclo.vhd` em `testbench.vhd` ajustando `BATERIA`, `ARQ_CODIGO => "code.txt"` e `ARQ_DADOS => "data.txt"`.
4. Crie as abas `code.txt` e `data.txt` com os arquivos da bateria desejada em `tests/` e clique em **Run**.

## Baterias de Validação Integrada

| Bateria | Pasta | Escopo Validado |
| :---: | :--- | :--- |
| **1** | `tests/01_r_addi/` | `ADD`, `SUB`, `AND`, `OR`, `XOR`, `SLT` e `ADDI` (incluindo imediato negativo com `IR[30]=1`) |
| **2** | `tests/02_lw_sw/` | `LW` e `SW` acessando a região de dados a partir de `0x2000` |
| **3** | `tests/03_branches/` | `BEQ` e `BNE` (desvios tomados e não tomados) |
| **4** | `tests/04_upper_jumps/` | `LUI`, `AUIPC`, `JAL`, `JALR` e proteção de `x0` |
| **5** | `tests/05_grupo_imm/` | `ORI`, `ANDI` e `XORI` com imediatos positivos e negativos |
| **6** | `tests/06_grupo_comp/` | `SLTI`, `SLTU` e `SLTIU` (casos de borda com e sem sinal) |
| **7** | `tests/07_grupo_shift/` | `SLL`, `SRL` e `SRA` (incluindo `rs2` > 31, que usa só os 5 bits inferiores) |
| **8** | `tests/08_grupo_shift_imm/` | `SLLI`, `SRLI` e `SRAI` (shamt 0, 4 e 31) e regressão de `ADDI` com `IR[30]=1` |
| **9** | `tests/09_grupo_branch/` | `BLT`, `BGE`, `BLTU` e `BGEU` (tomado, não tomado, igualdade, com e sem sinal e laço para trás) |
| **10** | `tests/10_mestre/` | Teste mestre: `Teste.asm` do professor com todos os grupos ativos (31 instruções) |
