library ieee;
use ieee.std_logic_1164.all;
use work.pkg_riscv.all;

-- Gera imediatos de 32 bits com extensao de sinal (tipos I, S, B, U, J).
-- Contrato com o Controle: tipos B e J sao entregues SEM o bit 0 implicito,
-- pois o deslocamento <<1 e feito no top_level (entrada BULA_IMM_SH).
entity imm_gen is
    port (
        instrucao : in  std_logic_vector(31 downto 0);
        imm_out   : out std_logic_vector(31 downto 0)
    );
end entity imm_gen;

architecture rtl of imm_gen is
begin
    -- TODO (Fase 2 - Joao Borges): extracao I, S, B, U e J
    imm_out <= (others => '0');
end architecture rtl;