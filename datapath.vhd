--================ datapath.vhd =================================
-- ELE344 Conception et architecture de processeurs
-- Hiver 2026, Ecole de technologie superieure
-- =============================================================
-- Description: 
--              Architecture Datapath
-- =============================================================
LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

ENTITY datapath IS
    PORT (
        Clk        : IN  std_logic;
        Reset      : IN  std_logic;
        MemtoReg   : IN  std_logic;
        Branch     : IN  std_logic;
        AluSrc     : IN  std_logic;
        RegDst     : IN  std_logic;
        RegWrite   : IN  std_logic;
        Jump       : IN  std_logic;
        MemReadIn  : IN  std_logic;
        MemWriteIn : IN  std_logic;
        AluControl : IN  std_logic_vector(3 downto 0);
        Instruction: IN  std_logic_vector(31 downto 0);
        ReadData   : IN  std_logic_vector(31 downto 0);
        MemReadOut : OUT std_logic;
        MemWriteOut: OUT std_logic;
        PC         : OUT std_logic_vector(31 downto 0);
        AluResult  : OUT std_logic_vector(31 downto 0);
        WriteData  : OUT std_logic_vector(31 downto 0)
    );
END datapath;

ARCHITECTURE cheminDonnee OF datapath IS

    -- --------------------------------------------------------
    -- Signaux internes : PC path
    -- --------------------------------------------------------
    signal PC_reg    : std_logic_vector(31 downto 0) := (others => '0');
    signal PCPlus4   : std_logic_vector(31 downto 0);
    signal PCBranch  : std_logic_vector(31 downto 0);
    signal PCJump    : std_logic_vector(31 downto 0);
    signal PCNextbr  : std_logic_vector(31 downto 0);
    signal PCNext    : std_logic_vector(31 downto 0);
    signal PCSrc     : std_logic;
    signal SignImmSh : std_logic_vector(31 downto 0);

    -- --------------------------------------------------------
    -- Signaux internes : Banc de registres et ALU
    -- --------------------------------------------------------
    signal SignImm    : std_logic_vector(31 downto 0);
    signal WriteReg   : std_logic_vector(4 downto 0);
    signal Result     : std_logic_vector(31 downto 0);
    signal RD1        : std_logic_vector(31 downto 0);
    signal RD2        : std_logic_vector(31 downto 0);
    signal SrcB       : std_logic_vector(31 downto 0);
    signal ALU_Result : std_logic_vector(31 downto 0);
    signal Zero       : std_logic;

BEGIN

    -- ============================================================
    -- Pass-through des signaux de contrôle mémoire
    -- ============================================================
    MemReadOut  <= MemReadIn;
    MemWriteOut <= MemWriteIn;

    -- ============================================================
    -- PC PATH (logique combinatoire)
    -- ============================================================

    PCPlus4   <= std_logic_vector(unsigned(PC_reg) + 4);
    SignImm   <= std_logic_vector(resize(signed(Instruction(15 downto 0)), 32));
    SignImmSh <= SignImm(29 downto 0) & "00";
    PCBranch  <= std_logic_vector(unsigned(PCPlus4) + unsigned(SignImmSh));
    PCJump    <= PCPlus4(31 downto 28) & Instruction(25 downto 0) & "00";
    PCSrc     <= Branch AND Zero;
    PCNextbr  <= PCBranch when PCSrc = '1' else PCPlus4;
    PCNext    <= PCJump   when Jump  = '1' else PCNextbr;

    -- Registre PC : bascule D synchrone, reset asynchrone actif haut
    PC_Proc : PROCESS(Clk, Reset)
    BEGIN
        IF Reset = '1' THEN
            PC_reg <= (others => '0');
        ELSIF rising_edge(Clk) THEN
            PC_reg <= PCNext;
        END IF;
    END PROCESS;

    PC <= PC_reg;

    -- ============================================================
    -- BANC DE REGISTRES
    -- ============================================================

    WriteReg <= Instruction(15 downto 11) when RegDst  = '1' else Instruction(20 downto 16);
    Result   <= ReadData                  when MemtoReg = '1' else ALU_Result;

    u_regfile : ENTITY WORK.RegFile
        PORT MAP (
            clk => Clk,
            we  => RegWrite,
            ra1 => Instruction(25 downto 21),
            ra2 => Instruction(20 downto 16),
            wa  => WriteReg,
            wd  => Result,
            rd1 => RD1,
            rd2 => RD2
        );

    -- ============================================================
    -- ALU
    -- ============================================================

    SrcB <= SignImm when AluSrc = '1' else RD2;

    u_ual : ENTITY WORK.UAL
        PORT MAP (
            ualControl => AluControl,
            srcA       => RD1,
            srcB       => SrcB,
            result     => ALU_Result,
            cout       => open,
            zero       => Zero
        );

    -- ============================================================
    -- SORTIES
    -- ============================================================
    AluResult <= ALU_Result;
    WriteData <= RD2;

END cheminDonnee;
