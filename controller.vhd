--================ controller.vhd =================================
-- ELE344 Conception et architecture de processeurs
-- AUTOMNE 2018, Ecole de technologie superieure
-- =============================================================
-- Description: 
--              Architecture Controleur
-- =============================================================


LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

ENTITY controller IS
PORT (
OP, Funct: IN std_logic_vector(5 downto 0);
MemtoReg,
MemWrite,
MemRead,
Branch,
AluSrc,
RegDst,
RegWrite,
Jump : OUT std_logic;
AluControl : OUT std_logic_vector(3 downto 0)

);
end controller;
ARCHITECTURE controleur OF controller IS

signal ALUOp  : std_logic_vector(1 DOWNTO 0);

begin

Process(OP)
BEGIN
    -- Valeurs par défaut
    RegDst   <= '0';
    ALUSrc   <= '0';
    MemtoReg <= '0';
    RegWrite <= '0';
    MemRead  <= '0';
    MemWrite <= '0';
    Branch   <= '0';
    Jump     <= '0';
    ALUOp    <= "00";

  case OP is

        -- R-Type (000000)
        when "000000" =>
            RegDst   <= '1';
            RegWrite <= '1';
            ALUOp    <= "10";

        -- LW (100011)
        when "100011" =>
            ALUSrc   <= '1';
            MemtoReg <= '1';
            RegWrite <= '1';
            MemRead  <= '1';
            

        -- SW (101011)
        when "101011" =>
            ALUSrc   <= '1';
            MemWrite <= '1';
            

        -- BEQ (000100)
        when "000100" =>
            Branch   <= '1';
            ALUOp    <= "01";

        -- ADDI (001000)
        when "001000" =>
            ALUSrc   <= '1';
            RegWrite <= '1';
            

        -- J (000010)
        when "000010" =>
            Jump <= '1';

        when others =>
            null;

    end case;
end process;


process(ALUOp, Funct)
begin
    case ALUOp is

		when "00" =>   ALUControl <= "0010";

      when "01" =>  ALUControl <= "0110";

      when "10" =>  
            case Funct is
                when "100000" => ALUControl <= "0010"; 
                when "100010" => ALUControl <= "0110"; 
                when "100100" => ALUControl <= "0000"; 
                when "100101" => ALUControl <= "0001"; 
                when "101010" => ALUControl <= "0111"; 
                when others   => ALUControl <= "0000";
            end case;

      when others => ALUControl <= "0000";

    end case;
end process;



END controleur;