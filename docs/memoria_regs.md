# Memoria, registradores e multiplexadores

Este conjunto de modulos forma a parte de armazenamento e selecao de dados do
datapath multiciclo. Em vez de executar uma instrucao inteira em um unico ciclo,
o processador conserva resultados intermediarios em registradores e reutiliza a
mesma ULA e a mesma memoria em ciclos diferentes.

## Memoria unificada

A memoria possui 4096 palavras, cada uma com 32 bits. O RISC-V fornece enderecos
em bytes, mas cada posicao deste vetor representa uma palavra de 4 bytes. Por
isso o indice interno e `endereco(13 downto 2)`: os bits 1 e 0 sao descartados e
os 12 bits seguintes selecionam uma das 4096 palavras.

Exemplos:

- `0x0000 / 4 = 0`: primeira palavra de codigo;
- `0x0004 / 4 = 1`: segunda palavra de codigo;
- `0x2000 / 4 = 2048`: primeira palavra de dados;
- `0x2004 / 4 = 2049`: segunda palavra de dados.

Os arquivos `tests/code.txt` e `tests/data.txt` contem uma palavra hexadecimal
por linha. Uma funcao impura com `textio` carrega codigo a partir do indice 0 e
dados a partir do indice 2048 no inicio da simulacao.

A leitura e combinacional: com `LeMem = '1'`, mudar o endereco muda a saida sem
esperar o clock. Isso e necessario nos estados de busca da instrucao e leitura
de `LW`. A escrita e sincrona: `SW` altera a memoria somente na borda de subida
quando `EscreveMem = '1'`.

## Banco de registradores

O banco contem 32 registradores de 32 bits e duas portas de leitura. `rs1` e
`rs2` sao lidos combinacionalmente, enquanto `rd` recebe um novo valor apenas na
borda de subida quando `EscreveReg = '1'`.

O registrador `x0` e uma regra da arquitetura RISC-V: seu valor deve ser sempre
zero. A implementacao ignora qualquer escrita com `rd = "00000"` e tambem forca
zero na leitura desse endereco.

## Registrador auxiliar de 32 bits

`reg32` e o bloco reutilizavel para PC, PCback, IR, MDR, A, B e SaidaULA. O reset
e assincrono e ativo em `'1'`: assim que o reset sobe, a saida vira zero sem
esperar o clock. Fora do reset, o dado e capturado na borda de subida apenas se
`en = '1'`.

Na integracao, alguns desses registradores ficarao sempre habilitados (`en =>
'1'`); PC, PCback e IR receberao enables vindos da unidade de controle.

## Multiplexadores

Os muxes nao armazenam dados: sao logica combinacional. O valor de `sel` escolhe
`in0`, `in1`, `in2` ou `in3`. A numeracao segue diretamente as constantes de
`pkg_riscv.vhd`, o contrato compartilhado entre o Controle e o Datapath.

## Como validar

No ModelSim, a partir da raiz do repositorio:

```tcl
do sim/run_memoria_regs.do
```

O testbench `tb/tb_memoria_regs.vhd` usa `assert` para encerrar com erro se algum
comportamento estiver incorreto. A mensagem final esperada e:

```text
tb_memoria_regs: TODOS OS TESTES PASSARAM
```

Perguntas importantes para saber responder:

1. Por que a memoria usa `endereco(13 downto 2)` e nao o endereco inteiro?
2. Por que a leitura e combinacional, mas a escrita e sincronizada pelo clock?
3. Como a implementacao impede que `x0` deixe de ser zero?
4. Qual e a diferenca entre reset assincrono e escrita sincrona?
5. Por que os multiplexadores precisam seguir a mesma ordem definida no pacote?
