library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Memoria unificada: 4096 palavras de 32 bits (indexada por endereco(13 downto 2)).
-- Codigo carregado a partir da palavra 0 (0x0000) e dados a partir da palavra 2048 (0x2000).
-- CONTRATO CRITICO COM A FSM:
--   * Leitura: COMBINACIONAL (assincrona) para atender S0_FETCH e S3_LW_MEM em 1 ciclo.
--   * Escrita: SINCRONA na borda de subida de clk quando EscreveMem = '1'.
entity memoria is
    generic (
        ARQ_CODIGO : string := "tests/code.txt";
        ARQ_DADOS  : string := "tests/data.txt"
    );
    port (
        clk          : in  std_logic;
        LeMem        : in  std_logic;
        EscreveMem   : in  std_logic;
        endereco     : in  std_logic_vector(31 downto 0);
        dado_escrita : in  std_logic_vector(31 downto 0);
        dado_leitura : out std_logic_vector(31 downto 0)
    );
end entity memoria;

architecture rtl of memoria is
begin
    -- TODO (Fase 2 - Marina): vetor 4096x32, carga via textio, leitura combinacional, escrita sincrona
    dado_leitura <= (others => '0');
end architecture rtl;