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
    signal res_int : std_logic_vector(31 downto 0);
begin
    process (A, B, alu_ctrl)
    begin
        case alu_ctrl is
            when ALU_ADD =>
                res_int <= std_logic_vector(signed(A) + signed(B));

            when ALU_SUB =>
                res_int <= std_logic_vector(signed(A) - signed(B));

            when ALU_AND =>
                res_int <= A and B;

            when ALU_OR =>
                res_int <= A or B;

            when ALU_XOR =>
                res_int <= A xor B;

            when ALU_SLT =>
                if signed(A) < signed(B) then
                    res_int <= x"00000001";
                else
                    res_int <= (others => '0');
                end if;

            when ALU_PASSB =>
                res_int <= B;

            -- TODO (Fase 4 - Joao Filipe / Grupo Comp): ALU_SLTU
            when ALU_SLTU =>
                res_int <= (others => '0');

            -- TODO (Fase 4 - Marina / Grupo Shift): ALU_SLL, ALU_SRL, ALU_SRA
            when ALU_SLL | ALU_SRL | ALU_SRA =>
                res_int <= (others => '0');

            when others =>
                res_int <= (others => '0');
        end case;
    end process;

    resultado <= res_int;
    zero      <= '1' when res_int = x"00000000" else '0';
end architecture rtl;