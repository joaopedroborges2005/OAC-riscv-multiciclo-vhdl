library ieee;
use ieee.std_logic_1164.all;
use work.pkg_riscv.all;

entity controle_ula is
    port (
        ALUOp    : in  std_logic_vector(2 downto 0);
        funct3   : in  std_logic_vector(2 downto 0); -- IR[14:12]
        funct7_5 : in  std_logic;                    -- IR[30] (usar APENAS em ALUOP_R e em SRLI/SRAI)
        alu_ctrl : out std_logic_vector(3 downto 0)
    );
end entity controle_ula;

architecture rtl of controle_ula is
begin
    process (ALUOp, funct3, funct7_5)
    begin
        case ALUOp is
            when ALUOP_ADD =>
                alu_ctrl <= ALU_ADD;

            -- Branches (estado S9). A ULA gera "zero" e o top_level decide:
            --   BEQ/BNE   : SUB  -> zero = (A = B)
            --   BLT/BGE   : SLT  -> zero = not (A < B)       (com sinal)
            --   BLTU/BGEU : SLTU -> zero = not (A <u B)      (sem sinal)
            when ALUOP_SUB =>
                case funct3 is
                    when "100" | "101" => alu_ctrl <= ALU_SLT;  -- BLT, BGE   (Grupo Branch)
                    when "110" | "111" => alu_ctrl <= ALU_SLTU; -- BLTU, BGEU (Grupo Branch)
                    when others        => alu_ctrl <= ALU_SUB;  -- BEQ, BNE
                end case;

            when ALUOP_LUI =>
                alu_ctrl <= ALU_PASSB;

            -- Instrucoes Tipo-R (usa funct3 e IR[30])
            when ALUOP_R =>
                case funct3 is
                    when F3_ADD_SUB =>
                        if funct7_5 = '1' then
                            alu_ctrl <= ALU_SUB;
                        else
                            alu_ctrl <= ALU_ADD;
                        end if;
                    when F3_SLL =>
                        alu_ctrl <= ALU_SLL;  -- Grupo Shift
                    when F3_SLT =>
                        alu_ctrl <= ALU_SLT;
                    when F3_SLTU =>
                        alu_ctrl <= ALU_SLTU; -- Grupo Comp
                    when F3_XOR =>
                        alu_ctrl <= ALU_XOR;
                    when F3_SRL_SRA =>
                        if funct7_5 = '1' then
                            alu_ctrl <= ALU_SRA; -- Grupo Shift (aritmetico)
                        else
                            alu_ctrl <= ALU_SRL; -- Grupo Shift (logico)
                        end if;
                    when F3_OR =>
                        alu_ctrl <= ALU_OR;
                    when F3_AND =>
                        alu_ctrl <= ALU_AND;
                    when others =>
                        alu_ctrl <= ALU_ADD;
                end case;

            -- Instrucoes Tipo-I ALU (usa funct3; funct7_5 SO em SRLI/SRAI, onde
            -- IR[31:25] e funct7. Em ADDI etc. IR[30] e bit do imediato.)
            when ALUOP_I =>
                case funct3 is
                    when F3_ADD_SUB =>
                        alu_ctrl <= ALU_ADD;  -- ADDI
                    when F3_SLL =>
                        alu_ctrl <= ALU_SLL;  -- SLLI  (Grupo Shift Imm)
                    when F3_SRL_SRA =>
                        if funct7_5 = '1' then
                            alu_ctrl <= ALU_SRA; -- SRAI (Grupo Shift Imm)
                        else
                            alu_ctrl <= ALU_SRL; -- SRLI (Grupo Shift Imm)
                        end if;
                    when F3_SLT =>
                        alu_ctrl <= ALU_SLT;  -- SLTI  (Grupo Comp)
                    when F3_SLTU =>
                        alu_ctrl <= ALU_SLTU; -- SLTIU (Grupo Comp)
                    when F3_XOR =>
                        alu_ctrl <= ALU_XOR;  -- XORI  (Grupo Imm)
                    when F3_OR =>
                        alu_ctrl <= ALU_OR;   -- ORI   (Grupo Imm)
                    when F3_AND =>
                        alu_ctrl <= ALU_AND;  -- ANDI  (Grupo Imm)
                    when others =>
                        alu_ctrl <= ALU_ADD;
                end case;

            when others =>
                alu_ctrl <= ALU_ADD;
        end case;
    end process;
end architecture rtl;