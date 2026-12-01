library ieee;
use ieee.std_logic_1164.all;

package pkg_riscv is

    -- Opcodes RV32I (IR[6:0])
    constant OP_R_TYPE : std_logic_vector(6 downto 0) := "0110011"; -- ADD, SUB, AND, OR, XOR, SLT, SLTU, SLL, SRL, SRA
    constant OP_I_ALU  : std_logic_vector(6 downto 0) := "0010011"; -- ADDI, ORI, ANDI, XORI, SLTI, SLTIU, SLLI, SRLI, SRAI
    constant OP_LOAD   : std_logic_vector(6 downto 0) := "0000011"; -- LW
    constant OP_STORE  : std_logic_vector(6 downto 0) := "0100011"; -- SW
    constant OP_BRANCH : std_logic_vector(6 downto 0) := "1100011"; -- BEQ, BNE, BLT, BGE, BLTU, BGEU
    constant OP_LUI    : std_logic_vector(6 downto 0) := "0110111"; -- LUI
    constant OP_AUIPC  : std_logic_vector(6 downto 0) := "0010111"; -- AUIPC
    constant OP_JAL    : std_logic_vector(6 downto 0) := "1101111"; -- JAL
    constant OP_JALR   : std_logic_vector(6 downto 0) := "1100111"; -- JALR

    -- funct3 (IR[14:12])
    constant F3_ADD_SUB : std_logic_vector(2 downto 0) := "000"; -- ADD, SUB, ADDI, BEQ, JALR
    constant F3_SLL     : std_logic_vector(2 downto 0) := "001"; -- SLL, BNE
    constant F3_SLT     : std_logic_vector(2 downto 0) := "010"; -- SLT, SLTI, LW, SW
    constant F3_SLTU    : std_logic_vector(2 downto 0) := "011"; -- SLTU, SLTIU
    constant F3_XOR     : std_logic_vector(2 downto 0) := "100"; -- XOR, XORI
    constant F3_SRL_SRA : std_logic_vector(2 downto 0) := "101"; -- SRL, SRA
    constant F3_OR      : std_logic_vector(2 downto 0) := "110"; -- OR, ORI
    constant F3_AND     : std_logic_vector(2 downto 0) := "111"; -- AND, ANDI

    -- ALUOp: Controle principal -> Controle_ULA (3 bits)
    constant ALUOP_ADD : std_logic_vector(2 downto 0) := "000"; -- PC+4, LW/SW addr, AUIPC, JAL/JALR
    constant ALUOP_SUB : std_logic_vector(2 downto 0) := "001"; -- Branch: SUB (BEQ/BNE), SLT (BLT/BGE), SLTU (BLTU/BGEU) via funct3
    constant ALUOP_R   : std_logic_vector(2 downto 0) := "010"; -- Tipo-R (usa funct3 + IR(30))
    constant ALUOP_I   : std_logic_vector(2 downto 0) := "011"; -- Tipo-I ALU (usa APENAS funct3)
    constant ALUOP_LUI : std_logic_vector(2 downto 0) := "100"; -- LUI (passa B direto)

    -- ALUControl: Controle_ULA -> ULA (4 bits, 11 operacoes)
    constant ALU_ADD   : std_logic_vector(3 downto 0) := "0000";
    constant ALU_SUB   : std_logic_vector(3 downto 0) := "0001";
    constant ALU_AND   : std_logic_vector(3 downto 0) := "0010";
    constant ALU_OR    : std_logic_vector(3 downto 0) := "0011";
    constant ALU_XOR   : std_logic_vector(3 downto 0) := "0100";
    constant ALU_SLT   : std_logic_vector(3 downto 0) := "0101";
    constant ALU_SLTU  : std_logic_vector(3 downto 0) := "0110";
    constant ALU_SLL   : std_logic_vector(3 downto 0) := "0111";
    constant ALU_SRL   : std_logic_vector(3 downto 0) := "1000";
    constant ALU_SRA   : std_logic_vector(3 downto 0) := "1001";
    constant ALU_PASSB : std_logic_vector(3 downto 0) := "1010";

    -- Selecao dos multiplexadores (contrato Controle <-> Datapath, fiel a Figura 1)
    -- OrigAULA: entrada A da ULA
    constant AULA_PC     : std_logic_vector(1 downto 0) := "00";
    constant AULA_A      : std_logic_vector(1 downto 0) := "01";
    constant AULA_PCBACK : std_logic_vector(1 downto 0) := "10";

    -- OrigBULA: entrada B da ULA
    constant BULA_B      : std_logic_vector(1 downto 0) := "00";
    constant BULA_4      : std_logic_vector(1 downto 0) := "01";
    constant BULA_IMM    : std_logic_vector(1 downto 0) := "10"; -- tipos I, S, U
    constant BULA_IMM_SH : std_logic_vector(1 downto 0) := "11"; -- imm << 1 (tipos B, J)

    -- Mem2Reg: dado escrito no banco de registradores
    constant M2R_ULA     : std_logic_vector(1 downto 0) := "00"; -- SaidaULA
    constant M2R_MDR     : std_logic_vector(1 downto 0) := "01"; -- registrador de dado da memoria
    constant M2R_PC      : std_logic_vector(1 downto 0) := "10"; -- PC (= PC+4 da instrucao atual)

    -- OrigPC: proximo valor do PC
    constant ORIGPC_ULA   : std_logic := '0'; -- saida direta da ULA (PC+4 no fetch)
    constant ORIGPC_SAIDA : std_logic := '1'; -- SaidaULA registrada (alvo de desvio/salto)

    -- IouD: endereco da memoria
    constant IOUD_PC  : std_logic := '0';
    constant IOUD_ULA : std_logic := '1'; -- SaidaULA (LW/SW)

end package pkg_riscv;