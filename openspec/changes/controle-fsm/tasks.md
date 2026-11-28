## 1. Contrato com o Datapath

- [x] 1.1 Receber do João Borges as respostas sobre BNE/funct3, ImmGen B/J, ordem dos muxes e LUI, e atualizar design.md e a spec (verificar: itens [A CONFIRMAR] do design resolvidos; feito em 2026-11-28)
- [x] 1.2 Definir constantes dos muxes conforme decisão 4 do design (OrigAULA 00=PC/01=A/10=PCback, OrigBULA, Mem2Reg, OrigPC, IouD) em `rtl/pkg_riscv.vhd` (verificar: `vcom -2008 rtl/pkg_riscv.vhd` compila sem erros; verificado com GHDL 4.1 `--std=08`)

## 2. Diagrama e tabela da FSM

- [x] 2.1 Desenhar o diagrama de estados (S0 a S14, em `docs/fsm_controle.md`) para o relatório (verificar: arquivo de imagem/diagrama presente e coerente com design.md)
- [x] 2.2 Montar a tabela de sinais por estado (verificar: cada cenário da spec tem a linha correspondente)

## 3. Módulo Controle

- [x] 3.1 Criar `rtl/controle/controle.vhd` com a entidade e a FSM de próximo estado a partir de `opcode` (verificar: `vcom -2008` compila sem erros; verificado com GHDL 4.1 `--std=08`, sem avisos)
- [x] 3.2 Implementar as saídas por estado conforme a tabela, incluindo opcode desconhecido e reset (verificar: compilação e testbench da tarefa 4)
- [x] 3.3 Descomentar o `vcom` do controle em `sim/run.do` e criar `sim/run_controle.do` para o teste unitário (verificar: `do sim/run.do` roda sem erros; mesma sequência de compilação verificado com GHDL 4.1 `--std=08`, ainda não rodado no ModelSim)

## 4. Testbench do Controle

- [x] 4.1 Criar `tb/tb_controle.vhd` que aplica cada opcode e confere a sequência de estados/sinais (verificar: simulação sem asserts falhando para LW, SW, R, I, BEQ/BNE, JAL, JALR, LUI, AUIPC e opcode inválido; GHDL: "TODOS OS TESTES PASSARAM", e uma versão sabotada do controle é detectada)
- [x] 4.2 Conferir o número de ciclos por instrução (verificar: 3/4/5 ciclos conforme a spec; checado automaticamente pelo tb, que exige o fetch da instrução seguinte no ciclo certo; capturas de waveform ficam para o relatório)

## 5. Integração e relatório

- [ ] 5.1 Validar no Top-Level as 15 instruções básicas com programas RARS (verificar: registradores/memória no ModelSim iguais ao RARS)
- [ ] 5.2 Escrever a seção Controle (FSM) do relatório com diagrama e waveforms (verificar: seção presente)
