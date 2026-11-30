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
    signal opcode : std_logic_vector(6 downto 0);
begin
    opcode <= instrucao(6 downto 0);

    process (instrucao, opcode)
    begin
        case opcode is
            -- Tipo I: ADDI, ORI, ANDI, XORI, SLTI, SLTIU, LW, JALR
            -- imm[11:0] = instr[31:20]
            when OP_I_ALU | OP_LOAD | OP_JALR =>
                imm_out <= (31 downto 12 => instrucao(31)) &
                           instrucao(31 downto 20);

            -- Tipo S: SW
            -- imm[11:5] = instr[31:25], imm[4:0] = instr[11:7]
            when OP_STORE =>
                imm_out <= (31 downto 12 => instrucao(31)) &
                           instrucao(31 downto 25) &
                           instrucao(11 downto 7);

            -- Tipo B: BEQ, BNE (entregue em meias-palavras, sem o bit 0)
            -- imm[11] = instr[31], imm[10] = instr[7],
            -- imm[9:4] = instr[30:25], imm[3:0] = instr[11:8]
            -- Apos <<1 no top_level, forma imm[12:1] & '0'.
            when OP_BRANCH =>
                imm_out <= (31 downto 11 => instrucao(31)) &
                           instrucao(7) &
                           instrucao(30 downto 25) &
                           instrucao(11 downto 8);

            -- Tipo U: LUI, AUIPC
            -- imm[31:12] = instr[31:12], imm[11:0] = 0
            when OP_LUI | OP_AUIPC =>
                imm_out <= instrucao(31 downto 12) & x"000";

            -- Tipo J: JAL (entregue em meias-palavras, sem o bit 0)
            -- imm[19] = instr[31], imm[18:11] = instr[19:12],
            -- imm[10] = instr[20], imm[9:0] = instr[30:21]
            -- Apos <<1 no top_level, forma imm[20:1] & '0'.
            when OP_JAL =>
                imm_out <= (31 downto 19 => instrucao(31)) &
                           instrucao(19 downto 12) &
                           instrucao(20) &
                           instrucao(30 downto 21);

            when others =>
                imm_out <= (others => '0');
        end case;
    end process;
end architecture rtl;