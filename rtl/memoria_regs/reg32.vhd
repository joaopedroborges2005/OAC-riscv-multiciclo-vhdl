library ieee;
use ieee.std_logic_1164.all;

-- Registrador generico de 32 bits (reset assincrono ativo em '1').
-- Para MDR, A, B e SaidaULA, instanciar com en => '1'.
entity reg32 is
    port (
        clk   : in  std_logic;
        reset : in  std_logic;
        en    : in  std_logic;
        d     : in  std_logic_vector(31 downto 0);
        q     : out std_logic_vector(31 downto 0)
    );
end entity reg32;

architecture rtl of reg32 is
begin
    process (clk, reset)
    begin
        if reset = '1' then
            q <= (others => '0');
        elsif rising_edge(clk) then
            if en = '1' then
                q <= d;
            end if;
        end if;
    end process;
end architecture rtl;
