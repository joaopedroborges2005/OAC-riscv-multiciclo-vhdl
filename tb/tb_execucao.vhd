library ieee;
use ieee.std_logic_1164.all;
use work.pkg_riscv.all;

entity tb_execucao is
end entity tb_execucao;

architecture sim of tb_execucao is
    -- Sinais do ImmGen
    signal instr   : std_logic_vector(31 downto 0) := (others => '0');
    signal imm_out : std_logic_vector(31 downto 0);

    -- Sinais do Controle_ULA
    signal alu_op   : std_logic_vector(2 downto 0) := ALUOP_ADD;
    signal funct3   : std_logic_vector(2 downto 0) := (others => '0');
    signal funct7_5 : std_logic := '0';
    signal alu_ctrl : std_logic_vector(3 downto 0);

    -- Sinais da ULA
    signal ula_a   : std_logic_vector(31 downto 0) := (others => '0');
    signal ula_b   : std_logic_vector(31 downto 0) := (others => '0');
    signal ula_res : std_logic_vector(31 downto 0);
    signal ula_z   : std_logic;
begin
    dut_imm : entity work.imm_gen
        port map (
            instrucao => instr,
            imm_out   => imm_out
        );

    dut_ctrl_ula : entity work.controle_ula
        port map (
            ALUOp    => alu_op,
            funct3   => funct3,
            funct7_5 => funct7_5,
            alu_ctrl => alu_ctrl
        );

    dut_ula : entity work.ula
        port map (
            A         => ula_a,
            B         => ula_b,
            alu_ctrl  => alu_ctrl,
            resultado => ula_res,
            zero      => ula_z
        );

    estimulo : process
    begin
        -----------------------------------------------------------------------
        -- 1. Testes do ImmGen (todos os 5 formatos: I, S, B, U, J)
        -----------------------------------------------------------------------
        -- Tipo I positivo: addi x5, x0, 0x0FF -> 0x0FF00293
        instr <= x"0FF00293";
        wait for 10 ns;
        assert imm_out = x"000000FF"
            report "ImmGen: Tipo I positivo (ADDI) falhou" severity failure;

        -- Tipo I negativo: addi x5, x0, -1 -> 0xFFF00293
        instr <= x"FFF00293";
        wait for 10 ns;
        assert imm_out = x"FFFFFFFF"
            report "ImmGen: Tipo I negativo (ADDI -1) falhou" severity failure;

        -- Tipo I (LW): lw s1, 4(s0) -> 0x00442483
        instr <= x"00442483";
        wait for 10 ns;
        assert imm_out = x"00000004"
            report "ImmGen: Tipo I (LW) falhou" severity failure;

        -- Tipo I (JALR): jalr x0, ra, -8 -> 0xFF808067
        instr <= x"FF808067";
        wait for 10 ns;
        assert imm_out = x"FFFFFFF8"
            report "ImmGen: Tipo I (JALR) falhou" severity failure;

        -- Tipo S positivo: sw s3, 8(s0) -> 0x01342423
        instr <= x"01342423";
        wait for 10 ns;
        assert imm_out = x"00000008"
            report "ImmGen: Tipo S positivo (SW) falhou" severity failure;

        -- Tipo S negativo: sw x1, -4(x2) -> 0xFE112E23
        instr <= x"FE112E23";
        wait for 10 ns;
        assert imm_out = x"FFFFFFFC"
            report "ImmGen: Tipo S negativo (SW) falhou" severity failure;

        -- Tipo B positivo: beq x0, x0, +16 -> 0x00000863 (sem <<1 = +8)
        instr <= x"00000863";
        wait for 10 ns;
        assert imm_out = x"00000008"
            report "ImmGen: Tipo B positivo falhou" severity failure;

        -- Tipo B bit 11 (instr[7]): offset +2048 -> 0x000000E3 (sem <<1 = +1024 = 0x400)
        instr <= x"000000E3";
        wait for 10 ns;
        assert imm_out = x"00000400"
            report "ImmGen: Tipo B bit 11 falhou" severity failure;

        -- Tipo B negativo: beq t0, x0, -4 -> 0xFE028EE3 (sem <<1 = -2 = 0xFFFFFFFE)
        instr <= x"FE028EE3";
        wait for 10 ns;
        assert imm_out = x"FFFFFFFE"
            report "ImmGen: Tipo B negativo falhou" severity failure;

        -- Tipo U (LUI): lui s0, 2 -> 0x00002437
        instr <= x"00002437";
        wait for 10 ns;
        assert imm_out = x"00002000"
            report "ImmGen: Tipo U (LUI) falhou" severity failure;

        -- Tipo U (AUIPC): auipc a0, 2 -> 0x00002517
        instr <= x"00002517";
        wait for 10 ns;
        assert imm_out = x"00002000"
            report "ImmGen: Tipo U (AUIPC) falhou" severity failure;

        -- Tipo J positivo: jal ra, +8 -> 0x008000EF (sem <<1 = +4)
        instr <= x"008000EF";
        wait for 10 ns;
        assert imm_out = x"00000004"
            report "ImmGen: Tipo J positivo falhou" severity failure;

        -- Tipo J negativo: jal x0, -4 -> 0xFFDFF06F (sem <<1 = -2 = 0xFFFFFFFE)
        instr <= x"FFDFF06F";
        wait for 10 ns;
        assert imm_out = x"FFFFFFFE"
            report "ImmGen: Tipo J negativo falhou" severity failure;

        -- Tipo J campos imm[19:12]=0xAB e imm[11]=1 -> 0x001AB06F (sem <<1 = 0x00055C00)
        instr <= x"001AB06F";
        wait for 10 ns;
        assert imm_out = x"00055C00"
            report "ImmGen: Tipo J campos superiores falhou" severity failure;

        -----------------------------------------------------------------------
        -- 2. Testes integrados Controle_ULA + ULA (15 instrucoes basicas)
        -----------------------------------------------------------------------
        -- ALUOP_ADD (15 + 63 = 78 = 0x4E)
        alu_op <= ALUOP_ADD; funct3 <= "000"; funct7_5 <= '1';
        ula_a  <= x"0000000F"; ula_b <= x"0000003F";
        wait for 10 ns;
        assert alu_ctrl = ALU_ADD and ula_res = x"0000004E" and ula_z = '0'
            report "ULA/Controle: ALUOP_ADD falhou" severity failure;

        -- ALUOP_SUB com valores iguais -> zero = '1' (BEQ)
        alu_op <= ALUOP_SUB; funct3 <= "000"; funct7_5 <= '0';
        ula_a  <= x"00000042"; ula_b <= x"00000042";
        wait for 10 ns;
        assert alu_ctrl = ALU_SUB and ula_res = x"00000000" and ula_z = '1'
            report "ULA/Controle: ALUOP_SUB (zero=1) falhou" severity failure;

        -- ALUOP_SUB com valores diferentes -> zero = '0' (BNE)
        ula_a <= x"00000001"; ula_b <= x"FFFFFFFF"; -- 1 - (-1) = 2
        wait for 10 ns;
        assert ula_res = x"00000002" and ula_z = '0'
            report "ULA/Controle: ALUOP_SUB (1 - (-1)) falhou" severity failure;

        -- ALUOP_I (ADDI com imediato negativo: funct7_5 = '1' NAO pode virar SUB!)
        alu_op <= ALUOP_I; funct3 <= F3_ADD_SUB; funct7_5 <= '1';
        ula_a  <= x"0000000A"; ula_b <= x"FFFFFFFF"; -- 10 + (-1) = 9
        wait for 10 ns;
        assert alu_ctrl = ALU_ADD and ula_res = x"00000009" and ula_z = '0'
            report "ULA/Controle: ADDI com IR(30)=1 virou SUB!" severity failure;

        -- ALUOP_R: ADD (funct7_5 = '0')
        alu_op <= ALUOP_R; funct3 <= F3_ADD_SUB; funct7_5 <= '0';
        ula_a  <= x"00000010"; ula_b <= x"00000020";
        wait for 10 ns;
        assert alu_ctrl = ALU_ADD and ula_res = x"00000030"
            report "ULA/Controle: Tipo-R ADD falhou" severity failure;

        -- ALUOP_R: SUB (funct7_5 = '1') -> -1 - 1 = -2 (0xFFFFFFFE)
        alu_op <= ALUOP_R; funct3 <= F3_ADD_SUB; funct7_5 <= '1';
        ula_a  <= x"FFFFFFFF"; ula_b <= x"00000001";
        wait for 10 ns;
        assert alu_ctrl = ALU_SUB and ula_res = x"FFFFFFFE" and ula_z = '0'
            report "ULA/Controle: Tipo-R SUB falhou" severity failure;

        -- ALUOP_R: AND (0x0FF and 0x7F0 = 0x0F0)
        alu_op <= ALUOP_R; funct3 <= F3_AND; funct7_5 <= '0';
        ula_a  <= x"000000FF"; ula_b <= x"000007F0";
        wait for 10 ns;
        assert alu_ctrl = ALU_AND and ula_res = x"000000F0"
            report "ULA/Controle: Tipo-R AND falhou" severity failure;

        -- ALUOP_R: OR (0x0FF or 0x7F0 = 0x7FF)
        alu_op <= ALUOP_R; funct3 <= F3_OR;
        wait for 10 ns;
        assert alu_ctrl = ALU_OR and ula_res = x"000007FF"
            report "ULA/Controle: Tipo-R OR falhou" severity failure;

        -- ALUOP_R: XOR (0x0FF xor 0x7F0 = 0x70F)
        alu_op <= ALUOP_R; funct3 <= F3_XOR;
        wait for 10 ns;
        assert alu_ctrl = ALU_XOR and ula_res = x"0000070F"
            report "ULA/Controle: Tipo-R XOR falhou" severity failure;

        -- ALUOP_R: SLT com sinal (-1 < 1 => 1)
        alu_op <= ALUOP_R; funct3 <= F3_SLT;
        ula_a  <= x"FFFFFFFF"; ula_b <= x"00000001";
        wait for 10 ns;
        assert alu_ctrl = ALU_SLT and ula_res = x"00000001" and ula_z = '0'
            report "ULA/Controle: Tipo-R SLT (-1 < 1) falhou" severity failure;

        -- ALUOP_R: SLT com sinal (1 < -1 => 0, zero='1')
        ula_a <= x"00000001"; ula_b <= x"FFFFFFFF";
        wait for 10 ns;
        assert ula_res = x"00000000" and ula_z = '1'
            report "ULA/Controle: Tipo-R SLT (1 < -1) falhou" severity failure;

        -- ALUOP_LUI: PASSB (ignora A e passa B direto)
        alu_op <= ALUOP_LUI; funct3 <= "000"; funct7_5 <= '0';
        ula_a  <= x"DEADBEEF"; ula_b <= x"00002000";
        wait for 10 ns;
        assert alu_ctrl = ALU_PASSB and ula_res = x"00002000" and ula_z = '0'
            report "ULA/Controle: ALUOP_LUI (PASSB) falhou" severity failure;
        -- Grupo Imm (ALUOP_I): ORI, ANDI, XORI (com funct7_5 = '1' ignorado)
        alu_op <= ALUOP_I; funct7_5 <= '1';

        funct3 <= F3_OR;
        ula_a  <= x"000000F0"; ula_b <= x"FFFFFF00"; -- -256 estendido em sinal
        wait for 10 ns;
        assert alu_ctrl = ALU_OR and ula_res = x"FFFFFFF0"
            report "ULA/Controle: Grupo Imm ORI falhou" severity failure;

        funct3 <= F3_AND;
        ula_a  <= x"FFFFFFF0"; ula_b <= x"FFFFFF80"; -- -128 estendido em sinal
        wait for 10 ns;
        assert alu_ctrl = ALU_AND and ula_res = x"FFFFFF80"
            report "ULA/Controle: Grupo Imm ANDI falhou" severity failure;

        funct3 <= F3_XOR;
        ula_a  <= x"000000FF"; ula_b <= x"FFFFFFFF"; -- -1 estendido em sinal
        wait for 10 ns;
        assert alu_ctrl = ALU_XOR and ula_res = x"FFFFFF00"
            report "ULA/Controle: Grupo Imm XORI falhou" severity failure;
        -- Grupo Comp: SLTI, SLTIU (ALUOP_I, funct7_5='1' ignorado) e SLTU (ALUOP_R)
        alu_op <= ALUOP_I; funct7_5 <= '1';
        funct3 <= F3_SLT;
        ula_a  <= x"FFFFFFFF"; ula_b <= x"00000001"; -- -1 < 1 (signed) => 1
        wait for 10 ns;
        assert alu_ctrl = ALU_SLT and ula_res = x"00000001"
            report "ULA/Controle: Grupo Comp SLTI falhou" severity failure;

        funct3 <= F3_SLTU;
        ula_a  <= x"00000001"; ula_b <= x"FFFFFFFF"; -- 1 <u 0xFFFFFFFF => 1
        wait for 10 ns;
        assert alu_ctrl = ALU_SLTU and ula_res = x"00000001"
            report "ULA/Controle: Grupo Comp SLTIU (1 <u -1) falhou" severity failure;

        alu_op <= ALUOP_R; funct7_5 <= '0'; funct3 <= F3_SLTU;
        ula_a  <= x"FFFFFFFF"; ula_b <= x"00000001"; -- 0xFFFFFFFF <u 1 => 0
        wait for 10 ns;
        assert alu_ctrl = ALU_SLTU and ula_res = x"00000000" and ula_z = '1'
            report "ULA/Controle: Grupo Comp SLTU (-1 <u 1) falhou" severity failure;

        -- Grupo Shift (ALUOP_R): SLL, SRL e SRA (testando mascara B(4 downto 0) com 36 -> 4)
        alu_op <= ALUOP_R; funct7_5 <= '0'; funct3 <= F3_SLL;
        ula_a  <= x"FF000000"; ula_b <= x"00000024"; -- shamt = 36 & 31 = 4
        wait for 10 ns;
        assert alu_ctrl = ALU_SLL and ula_res = x"F0000000"
            report "ULA/Controle: Grupo Shift SLL falhou" severity failure;

        funct7_5 <= '0'; funct3 <= F3_SRL_SRA;
        ula_a    <= x"FF000000"; ula_b <= x"00000024";
        wait for 10 ns;
        assert alu_ctrl = ALU_SRL and ula_res = x"0FF00000"
            report "ULA/Controle: Grupo Shift SRL falhou" severity failure;

        funct7_5 <= '1'; funct3 <= F3_SRL_SRA;
        ula_a    <= x"FF000000"; ula_b <= x"00000024";
        wait for 10 ns;
        assert alu_ctrl = ALU_SRA and ula_res = x"FFF00000"
            report "ULA/Controle: Grupo Shift SRA falhou" severity failure;
        report "tb_execucao: TODOS OS TESTES PASSARAM" severity note;
        wait;
    end process;
end architecture sim;