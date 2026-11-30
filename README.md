# Processador RISC-V Multiciclo em VHDL

Projeto da disciplina de Arquitetura e Organização de Computadores (OAC): implementação estrutural e comportamental em VHDL (VHDL-2008) de um processador RISC-V multiciclo de 32 bits, validado no ModelSim / EDA Playground com programas montados no RARS.

## Como Simular (ModelSim)

1. Abra o ModelSim e altere o diretório de trabalho para a pasta raiz do repositório (`File -> Change Directory`).
2. No console **Transcript**, execute:

```tcl
do sim/run.do
```

### Teste unitario da memoria e dos registradores

Para validar isoladamente a parte da Marina na Fase 2, execute na raiz:

```tcl
do sim/run_memoria_regs.do
```

O teste verifica a carga hexadecimal em `0x0` e `0x2000`, leitura combinacional,
escrita sincrona da memoria, banco 32x32 com `x0` protegido, `reg32` e todos os
multiplexadores. A explicacao dos modulos esta em `docs/memoria_regs.md`.
