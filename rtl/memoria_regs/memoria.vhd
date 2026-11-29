library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.std_logic_textio.all;

library std;
use std.textio.all;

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
    type memoria_t is array (0 to 4095) of std_logic_vector(31 downto 0);

    impure function carregar_memoria return memoria_t is
        variable conteudo : memoria_t := (others => (others => '0'));
        file arquivo       : text;
        variable estado    : file_open_status;
        variable linha     : line;
        variable palavra   : std_logic_vector(31 downto 0);
        variable valido    : boolean;
        variable indice    : natural;
    begin
        -- O dump hexadecimal de codigo ocupa a metade inferior da memoria.
        file_open(estado, arquivo, ARQ_CODIGO, read_mode);
        if estado = open_ok then
            indice := 0;
            while not endfile(arquivo) and indice <= 2047 loop
                readline(arquivo, linha);
                if linha /= null and linha.all'length > 0 then
                    hread(linha, palavra, valido);
                    if valido then
                        conteudo(indice) := palavra;
                        indice := indice + 1;
                    else
                        report "memoria: linha invalida em " & ARQ_CODIGO
                            severity warning;
                    end if;
                end if;
            end loop;
            file_close(arquivo);
        else
            report "memoria: nao foi possivel abrir " & ARQ_CODIGO
                severity warning;
        end if;

        -- Os dados comecam na palavra 2048, cujo endereco de byte e 0x2000.
        file_open(estado, arquivo, ARQ_DADOS, read_mode);
        if estado = open_ok then
            indice := 2048;
            while not endfile(arquivo) and indice <= 4095 loop
                readline(arquivo, linha);
                if linha /= null and linha.all'length > 0 then
                    hread(linha, palavra, valido);
                    if valido then
                        conteudo(indice) := palavra;
                        indice := indice + 1;
                    else
                        report "memoria: linha invalida em " & ARQ_DADOS
                            severity warning;
                    end if;
                end if;
            end loop;
            file_close(arquivo);
        else
            report "memoria: nao foi possivel abrir " & ARQ_DADOS
                severity warning;
        end if;

        return conteudo;
    end function;

    signal palavras : memoria_t := carregar_memoria;
begin
    -- endereco e expresso em bytes; eliminar os 2 bits inferiores converte
    -- para indice de palavra. 0x2000 / 4 = 2048.
    dado_leitura <= palavras(to_integer(unsigned(endereco(13 downto 2))))
                    when LeMem = '1' else
                    (others => '0');

    process (clk)
    begin
        if rising_edge(clk) then
            if EscreveMem = '1' then
                palavras(to_integer(unsigned(endereco(13 downto 2)))) <= dado_escrita;
            end if;
        end if;
    end process;
end architecture rtl;
