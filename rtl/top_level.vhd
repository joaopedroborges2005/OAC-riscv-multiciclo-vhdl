library ieee;
use ieee.std_logic_1164.all;
use work.pkg_riscv.all;

entity top_level is
    generic (
        ARQ_CODIGO : string := "tests/code.txt";
        ARQ_DADOS  : string := "tests/data.txt"
    );
    port (
        clk     : in  std_logic;
        reset   : in  std_logic;
        -- Saidas auxiliares para depuracao nas waveforms
        pc_out  : out std_logic_vector(31 downto 0);
        ir_out  : out std_logic_vector(31 downto 0);
        ula_out : out std_logic_vector(31 downto 0)
    );
end entity top_level;

architecture rtl of top_level is
begin
    -- TODO (Fase 3 - Joao Borges): interligar todos os modulos + deslocador <<1 + logica BEQ/BNE
    pc_out  <= (others => '0');
    ir_out  <= (others => '0');
    ula_out <= (others => '0');
end architecture rtl;