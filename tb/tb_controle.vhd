-- Testbench unitario do Controle (FSM multiciclo).
-- Para cada opcode, confere ciclo a ciclo todos os sinais de controle contra
-- a tabela esperada (docs/fsm_controle.md). Como cada instrucao seguinte
-- comeca conferindo o estado de fetch, o numero de ciclos tambem e verificado.

library ieee;
use ieee.std_logic_1164.all;
use work.pkg_riscv.all;

entity tb_controle is
end entity tb_controle;

architecture sim of tb_controle is

    constant PERIODO : time := 10 ns;

    signal clk    : std_logic := '0';
    signal reset  : std_logic := '1';
    signal opcode : std_logic_vector(6 downto 0) := (others => '0');
    signal fim    : boolean := false;

    signal EscrevePCCond, EscrevePC, IouD, EscreveMem, LeMem, EscreveIR : std_logic;
    signal OrigPC, EscrevePCB, EscreveReg : std_logic;
    signal ALUOp : std_logic_vector(2 downto 0);
    signal OrigAULA, OrigBULA, Mem2Reg : std_logic_vector(1 downto 0);

    type sinais_t is record
        pccond, pc, iou_d, mem_w, mem_r, ir, orig_pc, pcb, reg : std_logic;
        alu_op : std_logic_vector(2 downto 0);
        aula, bula, m2r : std_logic_vector(1 downto 0);
    end record;

    type seq_t is array (natural range <>) of sinais_t;

    -- Monta um conjunto de sinais esperado; o que nao for informado fica no
    -- valor padrao (nenhuma escrita).
    function s (
        pccond : std_logic := '0';
        pc     : std_logic := '0';
        iou_d   : std_logic := IOUD_PC;
        mem_w  : std_logic := '0';
        mem_r  : std_logic := '0';
        ir     : std_logic := '0';
        orig_pc : std_logic := ORIGPC_ULA;
        pcb    : std_logic := '0';
        reg    : std_logic := '0';
        alu_op  : std_logic_vector(2 downto 0) := ALUOP_ADD;
        aula   : std_logic_vector(1 downto 0) := AULA_PC;
        bula   : std_logic_vector(1 downto 0) := BULA_B;
        m2r    : std_logic_vector(1 downto 0) := M2R_ULA
    ) return sinais_t is
    begin
        return (pccond => pccond, pc => pc, iou_d => iou_d, mem_w => mem_w,
                mem_r => mem_r, ir => ir, orig_pc => orig_pc, pcb => pcb,
                reg => reg, alu_op => alu_op, aula => aula, bula => bula, m2r => m2r);
    end function;

    function str (x : sinais_t) return string is
    begin
        return "PCCond=" & std_logic'image(x.pccond) & " PC=" & std_logic'image(x.pc) &
               " IouD=" & std_logic'image(x.iou_d) & " EscMem=" & std_logic'image(x.mem_w) &
               " LeMem=" & std_logic'image(x.mem_r) & " EscIR=" & std_logic'image(x.ir) &
               " OrigPC=" & std_logic'image(x.orig_pc) & " EscPCB=" & std_logic'image(x.pcb) &
               " EscReg=" & std_logic'image(x.reg) & " ALUOp=" & to_string(x.alu_op) &
               " OrigAULA=" & to_string(x.aula) & " OrigBULA=" & to_string(x.bula) &
               " Mem2Reg=" & to_string(x.m2r);
    end function;

    -- Tabela esperada (independente da implementacao)
    constant E_RESET : sinais_t := s;
    constant E_S0  : sinais_t := s(mem_r => '1', ir => '1', pc => '1', pcb => '1',
                                   aula => AULA_PC, bula => BULA_4, alu_op => ALUOP_ADD,
                                   orig_pc => ORIGPC_ULA, iou_d => IOUD_PC);
    constant E_S1  : sinais_t := s(aula => AULA_PCBACK, bula => BULA_IMM_SH, alu_op => ALUOP_ADD);
    constant E_S2  : sinais_t := s(aula => AULA_A, bula => BULA_IMM, alu_op => ALUOP_ADD);
    constant E_S3  : sinais_t := s(mem_r => '1', iou_d => IOUD_ULA,
                                   aula => AULA_A, bula => BULA_IMM, alu_op => ALUOP_ADD);
    constant E_S4  : sinais_t := s(reg => '1', m2r => M2R_MDR);
    constant E_S5  : sinais_t := s(mem_w => '1', iou_d => IOUD_ULA,
                                   aula => AULA_A, bula => BULA_IMM, alu_op => ALUOP_ADD);
    constant E_S6  : sinais_t := s(aula => AULA_A, bula => BULA_B, alu_op => ALUOP_R);
    constant E_S7  : sinais_t := s(reg => '1', m2r => M2R_ULA);
    constant E_S8  : sinais_t := s(aula => AULA_A, bula => BULA_IMM, alu_op => ALUOP_I);
    constant E_S9  : sinais_t := s(aula => AULA_A, bula => BULA_B, alu_op => ALUOP_SUB,
                                   pccond => '1', orig_pc => ORIGPC_SAIDA);
    constant E_S10 : sinais_t := s(reg => '1', m2r => M2R_PC, pc => '1', orig_pc => ORIGPC_SAIDA);
    constant E_S11 : sinais_t := s(aula => AULA_PC, bula => BULA_IMM, alu_op => ALUOP_LUI);
    constant E_S12 : sinais_t := s(aula => AULA_PCBACK, bula => BULA_IMM, alu_op => ALUOP_ADD);
    constant E_S13 : sinais_t := s(aula => AULA_A, bula => BULA_IMM, alu_op => ALUOP_ADD);
    constant E_S14 : sinais_t := s(reg => '1', m2r => M2R_PC, pc => '1', orig_pc => ORIGPC_SAIDA);

    -- Sequencias esperadas por instrucao (comprimento = ciclos)
    constant SEQ_LW      : seq_t := (E_S0, E_S1, E_S2, E_S3, E_S4);        -- 5
    constant SEQ_SW      : seq_t := (E_S0, E_S1, E_S2, E_S5);              -- 4
    constant SEQ_R       : seq_t := (E_S0, E_S1, E_S6, E_S7);              -- 4
    constant SEQ_I       : seq_t := (E_S0, E_S1, E_S8, E_S7);              -- 4
    constant SEQ_BRANCH  : seq_t := (E_S0, E_S1, E_S9);                    -- 3
    constant SEQ_JAL     : seq_t := (E_S0, E_S1, E_S10);                   -- 3
    constant SEQ_JALR    : seq_t := (E_S0, E_S1, E_S13, E_S14);            -- 4
    constant SEQ_LUI     : seq_t := (E_S0, E_S1, E_S11, E_S7);             -- 4
    constant SEQ_AUIPC   : seq_t := (E_S0, E_S1, E_S12, E_S7);             -- 4
    constant SEQ_INVALID : seq_t := (E_S0, E_S1);                          -- volta ao fetch

begin

    dut : entity work.controle
        port map (
            clk => clk, reset => reset, opcode => opcode,
            EscrevePCCond => EscrevePCCond, EscrevePC => EscrevePC, IouD => IouD,
            EscreveMem => EscreveMem, LeMem => LeMem, EscreveIR => EscreveIR,
            OrigPC => OrigPC, ALUOp => ALUOp, OrigAULA => OrigAULA,
            OrigBULA => OrigBULA, EscrevePCB => EscrevePCB,
            EscreveReg => EscreveReg, Mem2Reg => Mem2Reg);

    clk <= not clk after PERIODO / 2 when not fim;

    estimulo : process
        variable erros : natural := 0;

        impure function atual return sinais_t is
        begin
            return (pccond => EscrevePCCond, pc => EscrevePC, iou_d => IouD,
                    mem_w => EscreveMem, mem_r => LeMem, ir => EscreveIR,
                    orig_pc => OrigPC, pcb => EscrevePCB, reg => EscreveReg,
                    alu_op => ALUOp, aula => OrigAULA, bula => OrigBULA, m2r => Mem2Reg);
        end function;

        procedure conferir (nome : string; ciclo : natural; esperado : sinais_t) is
        begin
            if atual /= esperado then
                erros := erros + 1;
                report nome & " ciclo " & integer'image(ciclo) & LF &
                       "  esperado: " & str(esperado) & LF &
                       "  obtido:   " & str(atual)
                    severity error;
            end if;
        end procedure;

        -- Ponto de amostragem: 2 ns apos a borda de subida.
        procedure proximo_ciclo is
        begin
            wait until rising_edge(clk);
            wait for 2 ns;
        end procedure;

        -- Chamado no ponto de amostragem do fetch da instrucao. Ao retornar,
        -- estamos no ponto de amostragem do ciclo seguinte ao ultimo estado.
        procedure executar (nome : string; op : std_logic_vector(6 downto 0); seq : seq_t) is
        begin
            opcode <= op;  -- IR so e lido a partir do decode
            for i in seq'range loop
                conferir(nome, i, seq(i));
                proximo_ciclo;
            end loop;
        end procedure;

    begin
        -- Reset: nenhuma escrita enquanto ativo
        wait for 3 ns;
        conferir("RESET", 0, E_RESET);
        wait until falling_edge(clk);
        reset <= '0';
        wait for 1 ns;

        -- Instrucoes basicas
        executar("LW",     OP_LOAD,   SEQ_LW);
        executar("SW",     OP_STORE,  SEQ_SW);
        executar("ADD",    OP_R_TYPE, SEQ_R);
        executar("ADDI",   OP_I_ALU,  SEQ_I);
        executar("BEQ/BNE",OP_BRANCH, SEQ_BRANCH);
        executar("JAL",    OP_JAL,    SEQ_JAL);
        executar("JALR",   OP_JALR,   SEQ_JALR);
        executar("LUI",    OP_LUI,    SEQ_LUI);
        executar("AUIPC",  OP_AUIPC,  SEQ_AUIPC);

        -- Adicionais usam os mesmos estados (SLTU = tipo-R, SLTIU = tipo-I)
        executar("SLTU",   OP_R_TYPE, SEQ_R);
        executar("SLTIU",  OP_I_ALU,  SEQ_I);

        -- Opcode desconhecido: volta ao fetch sem escrever nada
        executar("INVALIDO", "1111111", SEQ_INVALID);

        -- Depois do invalido a FSM segue normalmente
        executar("LW apos invalido", OP_LOAD, SEQ_LW);

        -- Reset no meio de uma instrucao (em S2 de um SW)
        opcode <= OP_STORE;
        conferir("SW antes do reset", 0, E_S0);
        proximo_ciclo;  -- S1
        proximo_ciclo;  -- S2
        conferir("SW antes do reset", 2, E_S2);
        reset <= '1';
        wait for 1 ns;
        conferir("RESET no meio", 0, E_RESET);
        proximo_ciclo;
        conferir("RESET no meio", 1, E_RESET);
        wait until falling_edge(clk);
        reset <= '0';
        wait for 1 ns;
        executar("ADD apos reset", OP_R_TYPE, SEQ_R);
        conferir("fetch final", 0, E_S0);

        if erros = 0 then
            report "tb_controle: TODOS OS TESTES PASSARAM" severity note;
        else
            report "tb_controle: " & integer'image(erros) & " ERRO(S)" severity failure;
        end if;
        fim <= true;
        wait;
    end process;

end architecture sim;
