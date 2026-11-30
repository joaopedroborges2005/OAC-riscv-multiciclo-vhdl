library ieee;
use ieee.std_logic_1164.all;

entity tb_memoria_regs is
end entity tb_memoria_regs;

architecture sim of tb_memoria_regs is
    constant PERIODO : time := 10 ns;

    signal clk : std_logic := '0';
    signal fim : boolean := false;

    signal mem_le, mem_escreve : std_logic := '0';
    signal mem_endereco, mem_dado_escrita, mem_dado_leitura : std_logic_vector(31 downto 0) := (others => '0');

    signal reset, escreve_reg : std_logic := '1';
    signal rs1, rs2, rd : std_logic_vector(4 downto 0) := (others => '0');
    signal dado_escrita_reg, dado1, dado2 : std_logic_vector(31 downto 0) := (others => '0');

    signal reg_en : std_logic := '0';
    signal reg_d, reg_q : std_logic_vector(31 downto 0) := (others => '0');

    signal sel2 : std_logic := '0';
    signal sel3, sel4 : std_logic_vector(1 downto 0) := (others => '0');
    signal mux2_y, mux3_y, mux4_y : std_logic_vector(31 downto 0);
begin
    clk <= not clk after PERIODO / 2 when not fim;

    dut_memoria : entity work.memoria
        generic map (
            ARQ_CODIGO => "tests/code.txt",
            ARQ_DADOS  => "tests/data.txt"
        )
        port map (
            clk => clk, LeMem => mem_le, EscreveMem => mem_escreve,
            endereco => mem_endereco, dado_escrita => mem_dado_escrita,
            dado_leitura => mem_dado_leitura
        );

    dut_banco : entity work.banco_registradores
        port map (
            clk => clk, reset => reset, EscreveReg => escreve_reg,
            rs1 => rs1, rs2 => rs2, rd => rd,
            dado_escrita => dado_escrita_reg, dado1 => dado1, dado2 => dado2
        );

    dut_reg32 : entity work.reg32
        port map (clk => clk, reset => reset, en => reg_en, d => reg_d, q => reg_q);

    dut_mux2 : entity work.mux2_32
        port map (sel => sel2, in0 => x"00000010", in1 => x"00000011", y => mux2_y);
    dut_mux3 : entity work.mux3_32
        port map (sel => sel3, in0 => x"00000020", in1 => x"00000021", in2 => x"00000022", y => mux3_y);
    dut_mux4 : entity work.mux4_32
        port map (sel => sel4, in0 => x"00000030", in1 => x"00000031", in2 => x"00000032", in3 => x"00000033", y => mux4_y);

    estimulo : process
    begin
        -- Reset assincrono: nao depende da borda do clock.
        wait for 1 ns;
        assert dado1 = x"00000000" and dado2 = x"00000000" and reg_q = x"00000000"
            report "reset assincrono falhou" severity failure;
        reset <= '0';

        -- Multiplexadores: cada codigo seleciona a entrada de mesmo numero.
        assert mux2_y = x"00000010" and mux3_y = x"00000020" and mux4_y = x"00000030"
            report "muxes falharam na selecao 0" severity failure;
        sel2 <= '1'; sel3 <= "01"; sel4 <= "01";
        wait for 1 ns;
        assert mux2_y = x"00000011" report "mux2 falhou" severity failure;
        assert mux3_y = x"00000021" report "mux3 falhou na selecao 1" severity failure;
        assert mux4_y = x"00000031" report "mux4 falhou na selecao 1" severity failure;
        sel3 <= "10"; sel4 <= "10";
        wait for 1 ns;
        assert mux3_y = x"00000022" report "mux3 falhou na selecao 2" severity failure;
        assert mux4_y = x"00000032" report "mux4 falhou na selecao 2" severity failure;
        sel3 <= "11"; sel4 <= "11";
        wait for 1 ns;
        assert mux3_y = x"00000000" report "mux3 deveria zerar a selecao invalida" severity failure;
        assert mux4_y = x"00000033" report "mux4 falhou" severity failure;

        -- reg32 so captura d quando en=1.
        reg_d <= x"A5A5A5A5";
        wait until rising_edge(clk);
        wait for 1 ns;
        assert reg_q = x"00000000" report "reg32 ignorou en=0" severity failure;
        reg_en <= '1';
        wait until rising_edge(clk);
        wait for 1 ns;
        assert reg_q = x"A5A5A5A5" report "reg32 nao capturou d" severity failure;
        reg_en <= '0';

        -- Banco: escrita sincrona em x5 e leitura combinacional pelas duas portas.
        rd <= "00101";
        dado_escrita_reg <= x"11223344";
        escreve_reg <= '1';
        wait until rising_edge(clk);
        wait for 1 ns;
        rs1 <= "00101"; rs2 <= "00101";
        wait for 1 ns;
        assert dado1 = x"11223344" and dado2 = x"11223344"
            report "banco: leitura/escrita de x5 falhou" severity failure;

        -- x0 permanece zero mesmo quando uma escrita e solicitada.
        rd <= "00000";
        dado_escrita_reg <= x"FFFFFFFF";
        wait until rising_edge(clk);
        wait for 1 ns;
        rs1 <= "00000"; rs2 <= "00000";
        wait for 1 ns;
        assert dado1 = x"00000000" and dado2 = x"00000000"
            report "banco: x0 foi alterado" severity failure;
        escreve_reg <= '0';

        -- Leitura da memoria e combinacional e respeita o sinal LeMem.
        mem_endereco <= x"00000000";
        mem_le <= '1';
        wait for 1 ns;
        assert mem_dado_leitura = x"DEADBEEF"
            report "memoria: carga de codigo em 0x0 falhou" severity failure;
        mem_endereco <= x"00000004";
        wait for 1 ns;
        assert mem_dado_leitura = x"00000013"
            report "memoria: indexacao da segunda palavra de codigo falhou" severity failure;
        mem_endereco <= x"00002000";
        wait for 1 ns;
        assert mem_dado_leitura = x"CAFEBABE"
            report "memoria: carga de dados em 0x2000 falhou" severity failure;
        mem_endereco <= x"00002004";
        wait for 1 ns;
        assert mem_dado_leitura = x"12345678"
            report "memoria: indexacao da segunda palavra de dados falhou" severity failure;
        mem_le <= '0';
        wait for 1 ns;
        assert mem_dado_leitura = x"00000000"
            report "memoria: LeMem=0 deveria zerar a saida" severity failure;

        -- Escrita em 0x2000 so se efetiva na borda de subida.
        mem_endereco <= x"00002000";
        mem_dado_escrita <= x"0BADCAFE";
        mem_escreve <= '1';
        mem_le <= '1';
        wait for 1 ns;
        assert mem_dado_leitura = x"CAFEBABE"
            report "memoria: escrita ocorreu antes da borda de subida" severity failure;
        wait until rising_edge(clk);
        wait for 1 ns;
        mem_escreve <= '0';
        mem_le <= '1';
        wait for 1 ns;
        assert mem_dado_leitura = x"0BADCAFE"
            report "memoria: escrita sincrona em 0x2000 falhou" severity failure;

        -- Escreve na primeira palavra de codigo e rele o valor gravado.
        wait until falling_edge(clk);
        mem_endereco <= x"00000000";
        mem_dado_escrita <= x"00100093";
        mem_escreve <= '1';
        wait for 1 ns;
        assert mem_dado_leitura = x"DEADBEEF"
            report "memoria: escrita em 0x0 ocorreu antes da borda de subida" severity failure;
        wait until rising_edge(clk);
        mem_escreve <= '0';
        wait for 1 ns;
        assert mem_dado_leitura = x"00100093"
            report "memoria: escrita sincrona em 0x0 falhou" severity failure;

        -- O reset posterior limpa o banco e o reg32.
        reset <= '1';
        wait for 1 ns;
        rs1 <= "00101";
        wait for 1 ns;
        assert dado1 = x"00000000" and reg_q = x"00000000"
            report "reset final falhou" severity failure;

        report "tb_memoria_regs: TODOS OS TESTES PASSARAM" severity note;
        fim <= true;
        wait;
    end process;
end architecture sim;
