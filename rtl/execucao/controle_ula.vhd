library ieee;
use ieee.std_logic_1164.all;
use work.pkg_riscv.all;

entity controle_ula is
    port (
        ALUOp    : in  std_logic_vector(2 downto 0);
        funct3   : in  std_logic_vector(2 downto 0); -- IR[14:12]
        funct7_5 : in  std_logic;                    -- IR[30] (usar APENAS em ALUOP_R)
        alu_ctrl : out std_logic_vector(3 downto 0)
    );
end entity controle_ula;

architecture rtl of controle_ula is
begin
    -- TODO (Fase 2 - Joao Borges): decodificacao base (15 instrucoes basicas)
    -- TODO (Fase 4): Grupo Imm (Joao Borges), Grupo Comp (Joao Filipe), Grupo Shift (Marina)
    alu_ctrl <= ALU_ADD;
end architecture rtl;