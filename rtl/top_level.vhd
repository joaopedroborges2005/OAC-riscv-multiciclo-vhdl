library ieee;
use ieee.std_logic_1164.all;
use work.pkg_riscv.all;

entity top_level is
    generic (
        ARQ_CODIGO : string := "tests/01_r_addi/code.txt";
        ARQ_DADOS  : string := "tests/01_r_addi/data.txt"
    );
    port (
        clk          : in  std_logic;
        reset        : in  std_logic;
        -- Saidas auxiliares para depuracao nas waveforms e validacao no testbench
        pc_out       : out std_logic_vector(31 downto 0);
        ir_out       : out std_logic_vector(31 downto 0);
        ula_out      : out std_logic_vector(31 downto 0);
        reg_we_out   : out std_logic;
        reg_rd_out   : out std_logic_vector(4 downto 0);
        reg_data_out : out std_logic_vector(31 downto 0);
        mem_we_out   : out std_logic;
        mem_addr_out : out std_logic_vector(31 downto 0);
        mem_data_out : out std_logic_vector(31 downto 0)
    );
end entity top_level;

architecture rtl of top_level is
    -- Sinais de controle (FSM -> Datapath)
    signal EscrevePCCond : std_logic;
    signal EscrevePC     : std_logic;
    signal IouD          : std_logic;
    signal EscreveMem    : std_logic;
    signal LeMem         : std_logic;
    signal EscreveIR     : std_logic;
    signal OrigPC        : std_logic;
    signal ALUOp         : std_logic_vector(2 downto 0);
    signal OrigAULA      : std_logic_vector(1 downto 0);
    signal OrigBULA      : std_logic_vector(1 downto 0);
    signal EscrevePCB    : std_logic;
    signal EscreveReg    : std_logic;
    signal Mem2Reg       : std_logic_vector(1 downto 0);

    -- Controle interno da ULA e logica de escrita do PC
    signal alu_ctrl : std_logic_vector(3 downto 0);
    signal zero     : std_logic;
    signal pc_en    : std_logic;

    -- Barramentos do caminho de dados (32 bits)
    signal pc               : std_logic_vector(31 downto 0);
    signal pc_next          : std_logic_vector(31 downto 0);
    signal pcback           : std_logic_vector(31 downto 0);
    signal mem_endereco     : std_logic_vector(31 downto 0);
    signal mem_dado_leitura : std_logic_vector(31 downto 0);
    signal ir               : std_logic_vector(31 downto 0);
    signal mdr              : std_logic_vector(31 downto 0);
    signal reg_dado_escrita : std_logic_vector(31 downto 0);
    signal reg_dado1        : std_logic_vector(31 downto 0);
    signal reg_dado2        : std_logic_vector(31 downto 0);
    signal reg_a            : std_logic_vector(31 downto 0);
    signal reg_b            : std_logic_vector(31 downto 0);
    signal imm              : std_logic_vector(31 downto 0);
    signal imm_sh1          : std_logic_vector(31 downto 0);
    signal ula_a            : std_logic_vector(31 downto 0);
    signal ula_b            : std_logic_vector(31 downto 0);
    signal ula_res          : std_logic_vector(31 downto 0);
    signal saida_ula        : std_logic_vector(31 downto 0);
    signal alvo_pc          : std_logic_vector(31 downto 0);
begin
    -- Logica de desvio condicional (funct3 = ir(14 downto 12)):
    --   BEQ  000: zero        BNE  001: not zero   (ULA = SUB)
    --   BLT  100: not zero    BGE  101: zero       (ULA = SLT,  1 se A <  B)
    --   BLTU 110: not zero    BGEU 111: zero       (ULA = SLTU, 1 se A <u B)
    -- ir(12) inverte BEQ->BNE e BGE->BLT; ir(14) inverte porque, com SLT/SLTU,
    -- "zero" significa "nao e menor".
    pc_en <= EscrevePC or (EscrevePCCond and (zero xor ir(12) xor ir(14)));

    -- Deslocador <<1 (entrada BULA_IMM_SH para tipos B e J)
    imm_sh1 <= imm(30 downto 0) & '0';

    ---------------------------------------------------------------------------
    -- Unidade de Controle (FSM)
    ---------------------------------------------------------------------------
    u_controle : entity work.controle
        port map (
            clk           => clk,
            reset         => reset,
            opcode        => ir(6 downto 0),
            EscrevePCCond => EscrevePCCond,
            EscrevePC     => EscrevePC,
            IouD          => IouD,
            EscreveMem    => EscreveMem,
            LeMem         => LeMem,
            EscreveIR     => EscreveIR,
            OrigPC        => OrigPC,
            ALUOp         => ALUOp,
            OrigAULA      => OrigAULA,
            OrigBULA      => OrigBULA,
            EscrevePCB    => EscrevePCB,
            EscreveReg    => EscreveReg,
            Mem2Reg       => Mem2Reg
        );

    ---------------------------------------------------------------------------
    -- Registradores de estado do Datapath
    ---------------------------------------------------------------------------
    u_pc : entity work.reg32
        port map (clk => clk, reset => reset, en => pc_en, d => pc_next, q => pc);

    u_pcback : entity work.reg32
        port map (clk => clk, reset => reset, en => EscrevePCB, d => pc, q => pcback);

    u_ir : entity work.reg32
        port map (clk => clk, reset => reset, en => EscreveIR, d => mem_dado_leitura, q => ir);

    u_mdr : entity work.reg32
        port map (clk => clk, reset => reset, en => '1', d => mem_dado_leitura, q => mdr);

    u_reg_a : entity work.reg32
        port map (clk => clk, reset => reset, en => '1', d => reg_dado1, q => reg_a);

    u_reg_b : entity work.reg32
        port map (clk => clk, reset => reset, en => '1', d => reg_dado2, q => reg_b);

    u_saida_ula : entity work.reg32
        port map (clk => clk, reset => reset, en => '1', d => ula_res, q => saida_ula);

    ---------------------------------------------------------------------------
    -- Memoria unificada (codigo em 0x0, dados em 0x2000) e Mux IouD
    ---------------------------------------------------------------------------
    u_mux_ioud : entity work.mux2_32
        port map (
            sel => IouD,
            in0 => pc,        -- IOUD_PC  ('0')
            in1 => saida_ula, -- IOUD_ULA ('1')
            y   => mem_endereco
        );

    u_memoria : entity work.memoria
        generic map (
            ARQ_CODIGO => ARQ_CODIGO,
            ARQ_DADOS  => ARQ_DADOS
        )
        port map (
            clk          => clk,
            LeMem        => LeMem,
            EscreveMem   => EscreveMem,
            endereco     => mem_endereco,
            dado_escrita => reg_b,
            dado_leitura => mem_dado_leitura
        );

    ---------------------------------------------------------------------------
    -- Banco de Registradores e Mux Mem2Reg
    ---------------------------------------------------------------------------
    u_mux_mem2reg : entity work.mux3_32
        port map (
            sel => Mem2Reg,
            in0 => saida_ula, -- M2R_ULA ("00")
            in1 => mdr,       -- M2R_MDR ("01")
            in2 => pc,        -- M2R_PC  ("10")
            y   => reg_dado_escrita
        );

    u_banco_regs : entity work.banco_registradores
        port map (
            clk          => clk,
            reset        => reset,
            EscreveReg   => EscreveReg,
            rs1          => ir(19 downto 15),
            rs2          => ir(24 downto 20),
            rd           => ir(11 downto 7),
            dado_escrita => reg_dado_escrita,
            dado1        => reg_dado1,
            dado2        => reg_dado2
        );

    ---------------------------------------------------------------------------
    -- Geracao de Imediato, Muxes da ULA, Controle da ULA e ULA
    ---------------------------------------------------------------------------
    u_imm_gen : entity work.imm_gen
        port map (
            instrucao => ir,
            imm_out   => imm
        );

    u_mux_orig_a : entity work.mux3_32
        port map (
            sel => OrigAULA,
            in0 => pc,     -- AULA_PC     ("00")
            in1 => reg_a,  -- AULA_A      ("01")
            in2 => pcback, -- AULA_PCBACK ("10")
            y   => ula_a
        );

    u_mux_orig_b : entity work.mux4_32
        port map (
            sel => OrigBULA,
            in0 => reg_b,       -- BULA_B      ("00")
            in1 => x"00000004", -- BULA_4      ("01")
            in2 => imm,         -- BULA_IMM    ("10")
            in3 => imm_sh1,     -- BULA_IMM_SH ("11")
            y   => ula_b
        );

    u_controle_ula : entity work.controle_ula
        port map (
            ALUOp    => ALUOp,
            funct3   => ir(14 downto 12),
            funct7_5 => ir(30),
            alu_ctrl => alu_ctrl
        );

    u_ula : entity work.ula
        port map (
            A         => ula_a,
            B         => ula_b,
            alu_ctrl  => alu_ctrl,
            resultado => ula_res,
            zero      => zero
        );

    ---------------------------------------------------------------------------
    -- Mux OrigPC
    ---------------------------------------------------------------------------
    -- JALR zera o bit 0 da soma rs1 + imediato antes de atualizar o PC.
    alvo_pc <= saida_ula(31 downto 1) & '0' when ir(6 downto 0) = OP_JALR
               else saida_ula;

    u_mux_orig_pc : entity work.mux2_32
        port map (
            sel => OrigPC,
            in0 => ula_res,   -- ORIGPC_ULA   ('0')
            in1 => alvo_pc,   -- ORIGPC_SAIDA ('1')
            y   => pc_next
        );

    ---------------------------------------------------------------------------
    -- Saidas de depuracao
    ---------------------------------------------------------------------------
    pc_out       <= pc;
    ir_out       <= ir;
    ula_out      <= saida_ula;
    reg_we_out   <= EscreveReg;
    reg_rd_out   <= ir(11 downto 7);
    reg_data_out <= reg_dado_escrita;
    mem_we_out   <= EscreveMem;
    mem_addr_out <= mem_endereco;
    mem_data_out <= reg_b;
end architecture rtl;
