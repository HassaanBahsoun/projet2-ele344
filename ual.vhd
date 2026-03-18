--================ alu.vhd =================================
-- ELE344 Conception et architecture de processeurs
-- AUTOMNE 2018, Ecole de technologie superieure
-- =============================================================
-- Description: 
--              Architecture RTL du UAL de N bits.
-- =============================================================

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

ENTITY UAL IS
  GENERIC (N : integer := 32);
  PORT (ualControl : IN  std_logic_vector(3 DOWNTO 0);
        srcA, srcB : IN  std_logic_vector(N-1 DOWNTO 0);
        result     : OUT std_logic_vector(N-1 DOWNTO 0);
        cout, zero : OUT std_logic);
END UAL;

ARCHITECTURE rtl OF UAL IS
  SIGNAL operation                    : std_logic_vector(1 DOWNTO 0);
  SIGNAL op1, op2                     : std_logic;
  SIGNAL somme, srcAMux, srcBMux, res : std_logic_vector(N-1 DOWNTO 0);
  SIGNAL retenueSomme                 : unsigned(N DOWNTO 0);
BEGIN
  operation <= ualControl(1 DOWNTO 0);
  op1       <= ualControl(3);
  op2       <= ualControl(2);

	srcAMux <= srcA WHEN op1 = '0' ELSE NOT srcA;
	srcBMux <= srcB WHEN op2 = '0' ELSE NOT srcB;
  -- autres enonces concurrents...
  
 retenueSomme <= unsigned('0' & srcAMux) + unsigned('0' & srcBMux) + unsigned'(0 => op2);
  somme <= std_logic_vector(retenueSomme(N-1 DOWNTO 0));

  -- Multiplexeur 4-a-1 pour generer le signal res
  PROCESS (operation, srcAMux, srcBMux, somme)
  BEGIN

  CASE operation IS
      WHEN "00" => res <= srcAMux AND srcBMux; 
      WHEN "01" => res <= srcAMux OR srcBMux;  
      WHEN "10" => res <= somme;               
      WHEN "11" =>                             
        res <= (OTHERS => '0');
        res(0) <= somme(N-1); 
      WHEN OTHERS => res <= (OTHERS => 'X');
    END CASE;
  
  END PROCESS;

  -- Assignation des sorties
  zero  <= '1' WHEN unsigned(res) = 0 ELSE '0';
  result <= res;
  COUT  <= std_logic(retenueSomme(N));
END rtl;