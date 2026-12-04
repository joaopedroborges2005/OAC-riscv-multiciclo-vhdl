library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_riscv.all;

entity tb_riscv_multiciclo is
    generic (
        BATERIA    : natural := 1;
        ARQ_CODIGO : string  := "tests/01_r_addi/code.txt";
        ARQ_DADOS  : string  := "tests/01_r_addi/data.txt"
    );
end entity tb_riscv_multiciclo;

architecture sim of tb_riscv_multiciclo is
    constant PERIODO   : time := 10 ns;
    constant HALT_INST : std_logic_vector(31 downto 0) := x"0000006F"; -- jal x0, 0

    signal clk          : std_logic := '0';
    signal reset        : std_logic := '1';
    signal fim          : boolean   := false;

    signal pc_out       : std_logic_vector(31 downto 0);
    signal ir_out       : std_logic_vector(31 downto 0);
    signal ula_out      : std_logic_vector(31 downto 0);
    signal reg_we_out   : std_logic;
    signal reg_rd_out   : std_logic_vector(4 downto 0);
    signal reg_data_out : std_logic_vector(31 downto 0);
    signal mem_we_out   : std_logic;
    signal mem_addr_out : std_logic_vector(31 downto 0);
    signal mem_data_out : std_logic_vector(31 downto 0);
begin
    clk <= not clk after PERIODO / 2 when not fim;

    dut : entity work.top_level
        generic map (
            ARQ_CODIGO => ARQ_CODIGO,
            ARQ_DADOS  => ARQ_DADOS
        )
        port map (
            clk          => clk,
            reset        => reset,
            pc_out       => pc_out,
            ir_out       => ir_out,
            ula_out      => ula_out,
            reg_we_out   => reg_we_out,
            reg_rd_out   => reg_rd_out,
            reg_data_out => reg_data_out,
            mem_we_out   => mem_we_out,
            mem_addr_out => mem_addr_out,
            mem_data_out => mem_data_out
        );

    estimulo : process
        type reg_shadow_t is array (0 to 31) of std_logic_vector(31 downto 0);
        -- Inicializa com 'X' (exceto x0=0) para garantir que cada registrador testado foi realmente escrito
        variable regs          : reg_shadow_t := (0 => (others => '0'), others => (others => 'X'));
        variable cnt_x5        : natural := 0;
        variable mem_sw_ok     : boolean := false;
        variable chegou_halt   : boolean := false;
        variable executou_jalr : boolean;
        variable jalr_pc_ok    : boolean := false;
        variable rd_idx        : natural;
    begin
        -- Pulso de reset assincrono
        reset <= '1';
        wait for 2 * PERIODO;
        wait until falling_edge(clk);
        reset <= '0';

        -- Executa ate encontrar a sentinela jal x0, 0 (maximo de 1000 ciclos)
        for ciclo in 1 to 1000 loop
            wait until rising_edge(clk);
            executou_jalr := BATERIA = 4 and reg_we_out = '1' and
                             ir_out(6 downto 0) = OP_JALR;

            -- Captura escrita em registrador no exato instante da borda de subida
            if reg_we_out = '1' then
                rd_idx := to_integer(unsigned(reg_rd_out));
                if rd_idx /= 0 then
                    regs(rd_idx) := reg_data_out;
                    if rd_idx = 5 then
                        cnt_x5 := cnt_x5 + 1;
                    end if;
                end if;
            end if;

            -- Captura escrita em memoria
            if mem_we_out = '1' then
                if mem_addr_out = x"00002008" and mem_data_out = x"0000004E" then
                    mem_sw_ok := true;
                end if;
            end if;

            wait for 1 ns;
            if executou_jalr then
                -- A memoria ignora os bits baixos do endereco. Confira o PC
                -- diretamente para distinguir 0x10 de 0x11.
                assert pc_out = x"00000010"
                    report "B4: JALR nao zerou o bit 0 do alvo 0x11"
                    severity failure;
                jalr_pc_ok := true;
            end if;
            if ir_out = HALT_INST then
                chegou_halt := true;
                exit;
            end if;
        end loop;

        assert chegou_halt
            report "Timeout: processador nao atingiu a instrucao de parada (jal x0, 0)"
            severity failure;

        case BATERIA is
            when 1 =>
                assert regs(1)  = x"000007F0" report "B1: x1 (ADDI 0x7F0) incorreto"   severity failure;
                assert regs(2)  = x"000000FF" report "B1: x2 (ADDI 0x0FF) incorreto"   severity failure;
                assert regs(3)  = x"000008EF" report "B1: x3 (ADD) incorreto"          severity failure;
                assert regs(4)  = x"000006F1" report "B1: x4 (SUB) incorreto"          severity failure;
                assert regs(5)  = x"000000F0" report "B1: x5 (AND) incorreto"          severity failure;
                assert regs(6)  = x"000007FF" report "B1: x6 (OR) incorreto"           severity failure;
                assert regs(7)  = x"0000070F" report "B1: x7 (XOR) incorreto"          severity failure;
                assert regs(8)  = x"FFFFFFFF" report "B1: x8 (ADDI -1) incorreto"      severity failure;
                assert regs(9)  = x"00000001" report "B1: x9 (ADDI 1) incorreto"       severity failure;
                assert regs(10) = x"00000001" report "B1: x10 (SLT -1 < 1) incorreto"  severity failure;
                assert regs(11) = x"00000000" report "B1: x11 (SLT 1 < -1) incorreto"  severity failure;
                report "BATERIA 1 (Tipo-R + ADDI): PASSOU!" severity note;

            when 2 =>
                assert regs(8)  = x"00002000" report "B2: x8 (LUI 0x2000) incorreto"   severity failure;
                assert regs(9)  = x"0000000F" report "B2: x9 (LW 0x2000) incorreto"    severity failure;
                assert regs(10) = x"0000003F" report "B2: x10 (LW 0x2004) incorreto"   severity failure;
                assert regs(11) = x"0000004E" report "B2: x11 (ADD 15+63) incorreto"   severity failure;
                assert mem_sw_ok              report "B2: SW em 0x2008 nao ocorreu"    severity failure;
                assert regs(12) = x"0000004E" report "B2: x12 (LW 0x2008) incorreto"   severity failure;
                report "BATERIA 2 (LW + SW em 0x2000): PASSOU!" severity note;

            when 3 =>
                assert cnt_x5  = 5            report "B3: contagem de desvios BEQ/BNE incorreta" severity failure;
                assert regs(5) = x"00000000"  report "B3: x5 final incorreto"                    severity failure;
                assert regs(6) = x"000000AA"  report "B3: x6 marcador final incorreto"           severity failure;
                report "BATERIA 3 (BEQ + BNE): PASSOU!" severity note;

            when 4 =>
                assert jalr_pc_ok report "B4: JALR nao foi verificado" severity failure;
                assert regs(7)  = x"0000001C" report "B4: x7 (JALR PC+4) incorreto" severity failure;
                assert regs(10) = x"00002000" report "B4: x10 (AUIPC 0x00) incorreto"  severity failure;
                assert regs(11) = x"00002004" report "B4: x11 (AUIPC 0x04) incorreto"  severity failure;
                assert regs(8)  = x"12345000" report "B4: x8 (LUI) incorreto"          severity failure;
                assert regs(1)  = x"00000010" report "B4: x1 (JAL ra) incorreto"       severity failure;
                assert regs(5)  = x"00000055" report "B4: x5 (subrotina) incorreto"    severity failure;
                assert regs(6)  = x"00000056" report "B4: x6 (apos JALR) incorreto"    severity failure;
                assert regs(0)  = x"00000000" report "B4: x0 foi alterado"             severity failure;
                report "BATERIA 4 (LUI + AUIPC + JAL + JALR): PASSOU!" severity note;
            when 5 =>
                assert regs(10) = x"000000FF" report "B5: x10 (ORI 0xFF) incorreto"       severity failure;
                assert regs(11) = x"000000F0" report "B5: x11 (ANDI 0xF0) incorreto"      severity failure;
                assert regs(12) = x"FFFFFF00" report "B5: x12 (XORI -1) incorreto"        severity failure;
                assert regs(13) = x"000007FF" report "B5: x13 (ORI 0x7FF) incorreto"      severity failure;
                assert regs(14) = x"FFFFFFF0" report "B5: x14 (ORI -256) incorreto"       severity failure;
                assert regs(15) = x"FFFFFF80" report "B5: x15 (ANDI -128) incorreto"      severity failure;
                assert regs(16) = x"00000700" report "B5: x16 (XORI 0x0FF) incorreto"     severity failure;
                report "BATERIA 5 (Grupo Imm: ORI + ANDI + XORI): PASSOU!" severity note;
            
            when 6 =>
                assert regs(1)  = x"FFFFFFFF" report "B6: x1 (-1) incorreto"                  severity failure;
                assert regs(2)  = x"00000001" report "B6: x2 (1) incorreto"                   severity failure;
                assert regs(3)  = x"0000000A" report "B6: x3 (10) incorreto"                  severity failure;
                assert regs(4)  = x"00000001" report "B6: x4 (SLTI -1 < 0) incorreto"         severity failure;
                assert regs(5)  = x"00000000" report "B6: x5 (SLTI 1 < -1) incorreto"         severity failure;
                assert regs(6)  = x"00000000" report "B6: x6 (SLTI 10 < 10) incorreto"        severity failure;
                assert regs(7)  = x"00000000" report "B6: x7 (SLTU 0xFFFFFFFF <u 1) incorreto" severity failure;
                assert regs(8)  = x"00000001" report "B6: x8 (SLTU 1 <u 0xFFFFFFFF) incorreto" severity failure;
                assert regs(9)  = x"00000000" report "B6: x9 (SLTU 1 <u 1) incorreto"         severity failure;
                assert regs(10) = x"00000001" report "B6: x10 (SLTIU 1 <u -1) incorreto"      severity failure;
                assert regs(11) = x"00000000" report "B6: x11 (SLTIU -1 <u 1) incorreto"      severity failure;
                assert regs(12) = x"00000001" report "B6: x12 (SLTIU 0 <u 1) incorreto"       severity failure;
                assert regs(13) = x"00000000" report "B6: x13 (SLTIU 1 <u 1) incorreto"       severity failure;
                report "BATERIA 6 (Grupo Comp: SLTI + SLTU + SLTIU): PASSOU!" severity note;

            when 7 =>
                assert regs(1)  = x"FF000000" report "B7: x1 (LUI 0xFF000) incorreto"         severity failure;
                assert regs(5)  = x"F0000000" report "B7: x5 (SLL << 4) incorreto"            severity failure;
                assert regs(6)  = x"0FF00000" report "B7: x6 (SRL >>u 4) incorreto"           severity failure;
                assert regs(7)  = x"FFF00000" report "B7: x7 (SRA neg >> 4) incorreto"        severity failure;
                assert regs(8)  = x"00000000" report "B7: x8 (SRA pos >> 4) incorreto"        severity failure;
                assert regs(9)  = x"000000F0" report "B7: x9 (SLL shamt=36->4) incorreto"     severity failure;
                assert regs(10) = x"0FF00000" report "B7: x10 (SRL shamt=36->4) incorreto"    severity failure;
                assert regs(11) = x"FFF00000" report "B7: x11 (SRA shamt=36->4) incorreto"    severity failure;
                assert regs(12) = x"FF000000" report "B7: x12 (SLL << 0) incorreto"           severity failure;
                report "BATERIA 7 (Grupo Shift: SLL + SRL + SRA): PASSOU!" severity note;

            when 8 =>
                assert regs(1)  = x"FF000000" report "B8: x1 (LUI 0xFF000) incorreto"         severity failure;
                assert regs(5)  = x"F0000000" report "B8: x5 (SLLI 4) incorreto"              severity failure;
                assert regs(6)  = x"0FF00000" report "B8: x6 (SRLI 4) incorreto"              severity failure;
                assert regs(7)  = x"FFF00000" report "B8: x7 (SRAI neg 4) incorreto"          severity failure;
                assert regs(8)  = x"00000003" report "B8: x8 (SRAI pos 2) incorreto"          severity failure;
                assert regs(9)  = x"80000000" report "B8: x9 (SLLI 31) incorreto"             severity failure;
                assert regs(10) = x"00000001" report "B8: x10 (SRLI 31) incorreto"            severity failure;
                assert regs(11) = x"FFFFFFFF" report "B8: x11 (SRAI 31) incorreto"            severity failure;
                assert regs(12) = x"FF000000" report "B8: x12 (SLLI 0) incorreto"             severity failure;
                assert regs(13) = x"FFFFFC00" report "B8: x13 (ADDI -1024, IR[30]=1) incorreto" severity failure;
                report "BATERIA 8 (Grupo Shift Imm: SLLI + SRLI + SRAI): PASSOU!" severity note;

            when 9 =>
                -- x10..x20 = 1 se o desvio seguiu o caminho certo (0x0EE se errou)
                assert regs(10) = x"00000001" report "B9: BLT tomado (-1 < 1) falhou"           severity failure;
                assert regs(11) = x"00000001" report "B9: BLT nao tomado (1 < -1) falhou"       severity failure;
                assert regs(12) = x"00000001" report "B9: BGE tomado (1 >= -1) falhou"          severity failure;
                assert regs(13) = x"00000001" report "B9: BGE tomado (5 >= 5) falhou"           severity failure;
                assert regs(14) = x"00000001" report "B9: BGE nao tomado (-1 >= 1) falhou"      severity failure;
                assert regs(15) = x"00000001" report "B9: BLTU tomado (1 <u -1) falhou"         severity failure;
                assert regs(16) = x"00000001" report "B9: BLTU nao tomado (-1 <u 1) falhou"     severity failure;
                assert regs(17) = x"00000001" report "B9: BGEU tomado (-1 >=u 1) falhou"        severity failure;
                assert regs(18) = x"00000001" report "B9: BGEU nao tomado (1 >=u -1) falhou"    severity failure;
                assert regs(19) = x"00000001" report "B9: BGEU tomado (5 >=u 5) falhou"         severity failure;
                assert regs(20) = x"00000001" report "B9: BLTU nao tomado (5 <u 5) falhou"      severity failure;
                assert regs(21) = x"00000005" report "B9: laco BLT para tras incorreto"         severity failure;
                report "BATERIA 9 (Grupo Branch: BLT + BGE + BLTU + BGEU): PASSOU!" severity note;

            when 10 =>
                -- Teste.asm do professor com todos os grupos (estado final igual ao RARS)
                assert regs(1)  = x"00000050" report "B10: ra incorreto"  severity failure;
                assert regs(5)  = x"FFFFFFFF" report "B10: t0 incorreto"  severity failure;
                assert regs(6)  = x"000003E8" report "B10: t1 incorreto"  severity failure;
                assert regs(7)  = x"FF000000" report "B10: t2 incorreto"  severity failure;
                assert regs(8)  = x"00000000" report "B10: s0 incorreto"  severity failure;
                assert regs(9)  = x"00000001" report "B10: s1 incorreto"  severity failure;
                assert regs(10) = x"00000004" report "B10: a0 incorreto"  severity failure;
                assert regs(11) = x"000000F0" report "B10: a1 incorreto"  severity failure;
                assert regs(12) = x"FFFFFF00" report "B10: a2 incorreto"  severity failure;
                assert regs(13) = x"000007FF" report "B10: a3 incorreto"  severity failure;
                assert regs(18) = x"00000000" report "B10: s2 incorreto"  severity failure;
                assert regs(19) = x"00000001" report "B10: s3 incorreto"  severity failure;
                assert regs(20) = x"00000000" report "B10: s4 incorreto"  severity failure;
                assert regs(21) = x"00000001" report "B10: s5 incorreto"  severity failure;
                assert regs(22) = x"000000F0" report "B10: s6 incorreto"  severity failure;
                assert regs(23) = x"000007FF" report "B10: s7 incorreto"  severity failure;
                assert regs(24) = x"0000070F" report "B10: s8 incorreto"  severity failure;
                assert regs(28) = x"0FF00000" report "B10: t3 incorreto"  severity failure;
                assert regs(29) = x"FFF00000" report "B10: t4 incorreto"  severity failure;
                assert regs(30) = x"F0000000" report "B10: t5 incorreto"  severity failure;
                assert mem_sw_ok              report "B10: SW em 0x2008 nao ocorreu" severity failure;
                report "BATERIA 10 (Teste mestre - todas as instrucoes): PASSOU!" severity note;

            when others =>
                report "Bateria desconhecida" severity failure;
        end case;

        fim <= true;
        wait;
    end process;
end architecture sim;
