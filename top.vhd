-- ================ top.vhd =================================
-- ELE344 Conception et architecture de processeurs
-- Hiver 2026, Ecole de technologie superieure
-- ============================================================
-- Description:
--                   Composant Top
-- ============================================================

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

ENTITY top IS
    PORT (
        clk       : IN  std_logic;
        reset     : IN  std_logic;
        PC        : OUT std_logic_vector(31 downto 0);
        WriteData : OUT std_logic_vector(31 downto 0);
        AluResult : OUT std_logic_vector(31 downto 0)
    );
END top;

ARCHITECTURE structural OF top IS

    -- --------------------------------------------------------
    -- Signaux internes
    -- --------------------------------------------------------
    signal s_PC          : std_logic_vector(31 downto 0);
    signal s_Instruction : std_logic_vector(31 downto 0);
    signal s_AluResult   : std_logic_vector(31 downto 0);
    signal s_WriteData   : std_logic_vector(31 downto 0);
    signal s_ReadData    : std_logic_vector(31 downto 0);
    signal s_MemWrite    : std_logic;
    signal s_MemRead     : std_logic;

BEGIN

    -- --------------------------------------------------------
    -- Instanciation de la memoire d instructions (imem)
    -- Entree  : PC (adresse)
    -- Sortie  : Instruction
    -- --------------------------------------------------------
    u_imem : ENTITY WORK.imem
        PORT MAP (
           adresse => s_PC(9 downto 2),
           data    => s_Instruction
        );

    -- --------------------------------------------------------
    -- Instanciation du processeur MIPS
    -- --------------------------------------------------------
    u_mips : ENTITY WORK.mips
        PORT MAP (
            clk         => clk,
            reset       => reset,
            Instruction => s_Instruction,
            ReadData    => s_ReadData,
            MemWrite    => s_MemWrite,
            MemRead     => s_MemRead,
            PC          => s_PC,
            AluResult   => s_AluResult,
            WriteData   => s_WriteData
        );

    -- --------------------------------------------------------
    -- Instanciation de la memoire de donnees (dmem)
    -- Entree  : AluResult (adresse), WriteData (donnee), MemWrite, clk
    -- Sortie  : ReadData
    -- --------------------------------------------------------
    u_dmem : ENTITY WORK.dmem
        PORT MAP (
               clk       => clk,
            MemWrite  => s_MemWrite,
            adresse   => s_AluResult,
            WriteData => s_WriteData,
            ReadData  => s_ReadData
        );

    -- --------------------------------------------------------
    -- Sorties du top
    -- --------------------------------------------------------
    PC        <= s_PC;
    WriteData <= s_WriteData;
    AluResult <= s_AluResult;

END structural;