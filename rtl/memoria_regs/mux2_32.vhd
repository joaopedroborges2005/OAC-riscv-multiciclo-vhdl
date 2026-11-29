library ieee;
use ieee.std_logic_1164.all;

entity mux2_32 is
    port (
        sel : in  std_logic;
        in0 : in  std_logic_vector(31 downto 0);
        in1 : in  std_logic_vector(31 downto 0);
        y   : out std_logic_vector(31 downto 0)
    );
end entity mux2_32;

architecture rtl of mux2_32 is
begin
    with sel select
        y <= in0             when '0',
             in1             when '1',
             (others => '0') when others;
end architecture rtl;
