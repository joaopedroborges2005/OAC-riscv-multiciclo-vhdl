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
    type banco_t is array (0 to 31) of std_logic_vector(31 downto 0);
    signal registradores : banco_t := (others => (others => '0'));
begin
    -- As duas leituras sao combinacionais: a saida acompanha rs1/rs2 sem
    -- esperar uma borda de clock. x0 e forçado a zero tambem na leitura.
    dado1 <= (others => '0') when rs1 = "00000" else
             registradores(to_integer(unsigned(rs1)));
    dado2 <= (others => '0') when rs2 = "00000" else
             registradores(to_integer(unsigned(rs2)));

    -- A escrita e sincrona. O reset e assincrono, seguindo o contrato dos
    -- demais registradores do datapath.
    process (clk, reset)
    begin
        if reset = '1' then
            registradores <= (others => (others => '0'));
        elsif rising_edge(clk) then
            if EscreveReg = '1' and rd /= "00000" then
                registradores(to_integer(unsigned(rd))) <= dado_escrita;
            end if;
        end if;
    end process;
end architecture rtl;
