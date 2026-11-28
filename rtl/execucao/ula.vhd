library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_riscv.all;

entity ula is
    port (
        A         : in  std_logic_vector(31 downto 0);
        B         : in  std_logic_vector(31 downto 0);
        alu_ctrl  : in  std_logic_vector(3 downto 0);
        resultado : out std_logic_vector(31 downto 0);
        zero      : out std_logic
    );
end entity ula;

architecture rtl of ula is
begin
    -- TODO (Fase 2 - Joao Borges): operacoes basicas + ALU_PASSB
    -- TODO (Fase 4 - Joao Filipe): ALU_SLTU
    -- TODO (Fase 4 - Marina): ALU_SLL, ALU_SRL, ALU_SRA
    resultado <= (others => '0');
    zero      <= '0';
end architecture rtl;