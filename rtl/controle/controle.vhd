-- Unidade de controle do RISC-V multiciclo (FSM Moore).
-- Entrada: opcode = IR[6:0]. Saidas: sinais de controle da Figura 1.
-- BEQ/BNE: o Controle so ativa EscrevePCCond; o Top-Level decide com
--   pc_en <= EscrevePC or (EscrevePCCond and (zero xor ir(12))).
-- Diagrama e tabela de sinais: docs/fsm_controle.md

library ieee;
use ieee.std_logic_1164.all;
use work.pkg_riscv.all;

entity controle is
    port (
        clk           : in  std_logic;
        reset         : in  std_logic;  -- assincrono, ativo em '1'
        opcode        : in  std_logic_vector(6 downto 0);

        EscrevePCCond : out std_logic;
        EscrevePC     : out std_logic;
        IouD          : out std_logic;
        EscreveMem    : out std_logic;
        LeMem         : out std_logic;
        EscreveIR     : out std_logic;
        OrigPC        : out std_logic;
        ALUOp         : out std_logic_vector(2 downto 0);
        OrigAULA      : out std_logic_vector(1 downto 0);
        OrigBULA      : out std_logic_vector(1 downto 0);
        EscrevePCB    : out std_logic;
        EscreveReg    : out std_logic;
        Mem2Reg       : out std_logic_vector(1 downto 0)
    );
end entity controle;

architecture rtl of controle is

    type estado_t is (
        S0_FETCH,      -- IR <= Mem[PC]; PC <= PC+4; PCback <= PC
        S1_DECODE,     -- A, B lidos; SaidaULA <= PCback + (imm << 1)
        S2_MEMADDR,    -- SaidaULA <= A + imm            (LW, SW)
        S3_LW_MEM,     -- MDR <= Mem[SaidaULA]
        S4_LW_WB,      -- rd <= MDR
        S5_SW_MEM,     -- Mem[SaidaULA] <= B
        S6_R_EXEC,     -- SaidaULA <= A op B             (tipo-R)
        S7_ULA_WB,     -- rd <= SaidaULA                 (tipo-R, tipo-I, LUI, AUIPC)
        S8_I_EXEC,     -- SaidaULA <= A op imm           (tipo-I ALU)
        S9_BRANCH,     -- A - B -> zero; se desvia, PC <= SaidaULA
        S10_JAL,       -- rd <= PC; PC <= SaidaULA
        S11_LUI_EXEC,  -- SaidaULA <= imm (PASSB)
        S12_AUIPC_EXEC,-- SaidaULA <= PCback + imm
        S13_JALR_EXEC, -- SaidaULA <= A + imm
        S14_JALR_WB    -- rd <= PC; PC <= SaidaULA
    );

    signal estado, prox_estado : estado_t;

begin

    -- Registrador de estado
    process (clk, reset)
    begin
        if reset = '1' then
            estado <= S0_FETCH;
        elsif rising_edge(clk) then
            estado <= prox_estado;
        end if;
    end process;

    -- Logica de proximo estado
    process (estado, opcode)
    begin
        case estado is
            when S0_FETCH =>
                prox_estado <= S1_DECODE;

            when S1_DECODE =>
                case opcode is
                    when OP_LOAD | OP_STORE => prox_estado <= S2_MEMADDR;
                    when OP_R_TYPE          => prox_estado <= S6_R_EXEC;
                    when OP_I_ALU           => prox_estado <= S8_I_EXEC;
                    when OP_BRANCH          => prox_estado <= S9_BRANCH;
                    when OP_JAL             => prox_estado <= S10_JAL;
                    when OP_LUI             => prox_estado <= S11_LUI_EXEC;
                    when OP_AUIPC           => prox_estado <= S12_AUIPC_EXEC;
                    when OP_JALR            => prox_estado <= S13_JALR_EXEC;
                    when others             => prox_estado <= S0_FETCH; -- opcode desconhecido
                end case;

            when S2_MEMADDR =>
                if opcode = OP_LOAD then
                    prox_estado <= S3_LW_MEM;
                else
                    prox_estado <= S5_SW_MEM;
                end if;

            when S3_LW_MEM      => prox_estado <= S4_LW_WB;
            when S6_R_EXEC      => prox_estado <= S7_ULA_WB;
            when S8_I_EXEC      => prox_estado <= S7_ULA_WB;
            when S11_LUI_EXEC   => prox_estado <= S7_ULA_WB;
            when S12_AUIPC_EXEC => prox_estado <= S7_ULA_WB;
            when S13_JALR_EXEC  => prox_estado <= S14_JALR_WB;

            -- S4, S5, S7, S9, S10, S14: fim da instrucao
            when others         => prox_estado <= S0_FETCH;
        end case;
    end process;

    -- Saidas (Moore). Durante o reset todos os sinais ficam inativos.
    process (estado, reset)
    begin
        -- Valores padrao: nada e escrito
        EscrevePCCond <= '0';
        EscrevePC     <= '0';
        IouD          <= IOUD_PC;
        EscreveMem    <= '0';
        LeMem         <= '0';
        EscreveIR     <= '0';
        OrigPC        <= ORIGPC_ULA;
        ALUOp         <= ALUOP_ADD;
        OrigAULA      <= AULA_PC;
        OrigBULA      <= BULA_B;
        EscrevePCB    <= '0';
        EscreveReg    <= '0';
        Mem2Reg       <= M2R_ULA;

        if reset = '0' then
            case estado is
                when S0_FETCH =>
                    LeMem      <= '1';
                    IouD       <= IOUD_PC;
                    EscreveIR  <= '1';
                    OrigAULA   <= AULA_PC;
                    OrigBULA   <= BULA_4;
                    ALUOp      <= ALUOP_ADD;
                    OrigPC     <= ORIGPC_ULA;
                    EscrevePC  <= '1';
                    EscrevePCB <= '1';

                when S1_DECODE =>
                    OrigAULA <= AULA_PCBACK;
                    OrigBULA <= BULA_IMM_SH;
                    ALUOp    <= ALUOP_ADD;

                when S2_MEMADDR =>
                    OrigAULA <= AULA_A;
                    OrigBULA <= BULA_IMM;
                    ALUOp    <= ALUOP_ADD;

                when S3_LW_MEM =>
                    LeMem    <= '1';
                    IouD     <= IOUD_ULA;
                    -- mantem A + imm para SaidaULA continuar estavel
                    OrigAULA <= AULA_A;
                    OrigBULA <= BULA_IMM;
                    ALUOp    <= ALUOP_ADD;

                when S4_LW_WB =>
                    EscreveReg <= '1';
                    Mem2Reg    <= M2R_MDR;

                when S5_SW_MEM =>
                    EscreveMem <= '1';
                    IouD       <= IOUD_ULA;
                    OrigAULA   <= AULA_A;
                    OrigBULA   <= BULA_IMM;
                    ALUOp      <= ALUOP_ADD;

                when S6_R_EXEC =>
                    OrigAULA <= AULA_A;
                    OrigBULA <= BULA_B;
                    ALUOp    <= ALUOP_R;

                when S7_ULA_WB =>
                    EscreveReg <= '1';
                    Mem2Reg    <= M2R_ULA;

                when S8_I_EXEC =>
                    OrigAULA <= AULA_A;
                    OrigBULA <= BULA_IMM;
                    ALUOp    <= ALUOP_I;

                when S9_BRANCH =>
                    OrigAULA      <= AULA_A;
                    OrigBULA      <= BULA_B;
                    ALUOp         <= ALUOP_SUB;
                    EscrevePCCond <= '1';
                    OrigPC        <= ORIGPC_SAIDA;

                when S10_JAL =>
                    EscreveReg <= '1';
                    Mem2Reg    <= M2R_PC;
                    EscrevePC  <= '1';
                    OrigPC     <= ORIGPC_SAIDA;

                when S11_LUI_EXEC =>
                    OrigAULA <= AULA_PC;  -- don't care (PASSB ignora A)
                    OrigBULA <= BULA_IMM;
                    ALUOp    <= ALUOP_LUI;

                when S12_AUIPC_EXEC =>
                    OrigAULA <= AULA_PCBACK;
                    OrigBULA <= BULA_IMM;
                    ALUOp    <= ALUOP_ADD;

                when S13_JALR_EXEC =>
                    OrigAULA <= AULA_A;
                    OrigBULA <= BULA_IMM;
                    ALUOp    <= ALUOP_ADD;

                when S14_JALR_WB =>
                    EscreveReg <= '1';
                    Mem2Reg    <= M2R_PC;
                    EscrevePC  <= '1';
                    OrigPC     <= ORIGPC_SAIDA;
            end case;
        end if;
    end process;

end architecture rtl;
