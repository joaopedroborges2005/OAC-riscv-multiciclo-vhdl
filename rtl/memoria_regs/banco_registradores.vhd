library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- 32 registradores de 32 bits. x0 fixo em 0 (ignora escritas em rd = "00000").
-- Leitura combinacional; escrita sincrona em rising_edge(clk) com EscreveReg = '1'.
entity banco_registradores is
    port (
        clk          : in  std_logic;
        reset        : in  std_logic;
        EscreveReg   : in  std_logic;
        rs1          : in  std_logic_vector(4 downto 0);
        rs2          : in  std_logic_vector(4 downto 0);
        rd           : in  std_logic_vector(4 downto 0);
        dado_escrita : in  std_logic_vector(31 downto 0);
        dado1        : out std_logic_vector(31 downto 0);
        dado2        : out std_logic_vector(31 downto 0)
    );
end entity banco_registradores;

architecture rtl of banco_registradores is
begin
    -- TODO (Fase 2 - Marina): banco 32x32 com protecao de x0
    dado1 <= (others => '0');
    dado2 <= (others => '0');
end architecture rtl;