-- ================ mips.vhd =================================
-- ELE344 Conception et architecture de processeurs
-- Hiver 2026, Ecole de technologie superieure
-- ============================================================
-- Description:
--                   Composant MIPS 
-- ============================================================



LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

ENTITY mips IS
    PORT (
        clk         : IN  std_logic;
        reset       : IN  std_logic;
        Instruction : IN  std_logic_vector(31 downto 0);
        ReadData    : IN  std_logic_vector(31 downto 0);
        MemWrite    : OUT std_logic;
        MemRead     : OUT std_logic;
        PC          : OUT std_logic_vector(31 downto 0);
        AluResult   : OUT std_logic_vector(31 downto 0);
        WriteData   : OUT std_logic_vector(31 downto 0)
    );
END mips;

ARCHITECTURE structural OF mips IS

    -- --------------------------------------------------------
    -- Signaux internes : fils entre Controller et Datapath
    -- --------------------------------------------------------
    signal s_MemtoReg   : std_logic;
    signal s_MemWrite   : std_logic;
    signal s_MemRead    : std_logic;
    signal s_Branch     : std_logic;
    signal s_AluSrc     : std_logic;
    signal s_RegDst     : std_logic;
    signal s_RegWrite   : std_logic;
    signal s_Jump       : std_logic;
    signal s_AluControl : std_logic_vector(3 downto 0);

BEGIN

    -- --------------------------------------------------------
    -- Instanciation du Controller
    -- --------------------------------------------------------
    u_controller : ENTITY WORK.controller
        PORT MAP (
            OP         => Instruction(31 downto 26),
            Funct      => Instruction(5 downto 0),
            MemtoReg   => s_MemtoReg,
            MemWrite   => s_MemWrite,
            MemRead    => s_MemRead,
            Branch     => s_Branch,
            AluSrc     => s_AluSrc,
            RegDst     => s_RegDst,
            RegWrite   => s_RegWrite,
            Jump       => s_Jump,
            AluControl => s_AluControl
        );

    -- --------------------------------------------------------
    -- Instanciation du Datapath
    -- --------------------------------------------------------
    u_datapath : ENTITY WORK.datapath
        PORT MAP (
            Clk         => clk,
            Reset       => reset,
            MemtoReg    => s_MemtoReg,
            Branch      => s_Branch,
            AluSrc      => s_AluSrc,
            RegDst      => s_RegDst,
            RegWrite    => s_RegWrite,
            Jump        => s_Jump,
            MemReadIn   => s_MemRead,
            MemWriteIn  => s_MemWrite,
            AluControl  => s_AluControl,
            Instruction => Instruction,
            ReadData    => ReadData,
            MemReadOut  => MemRead,
            MemWriteOut => MemWrite,
            PC          => PC,
            AluResult   => AluResult,
            WriteData   => WriteData
        );

END structural;