--========================= imem.vhd ============================
-- ELE-343 Conception des syst�mes ordin�s
-- HIVER 2017, Ecole de technologie sup�rieure
-- Auteur : Chakib Tadj, Vincent Trudel-Lapierre, Yves Blaqui�re
-- Update: Hachem Bensalem, Janvier 2025
-- =============================================================
-- Description: imem        
-- =============================================================

LIBRARY ieee;
LIBRARY std;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

ENTITY imem IS -- Memoire d'instructions
  PORT (adresse : IN  std_logic_vector(7 DOWNTO 0); -- Ce signal corresponds au signal PC(9 DOWNTO 2)
                                                    
        data : OUT std_logic_vector(31 DOWNTO 0));
END;  -- imem;

ARCHITECTURE imem_arch OF imem IS

  CONSTANT TAILLE_ROM : positive := 19;  -- taille de la rom (modifier au besoin)
  TYPE romtype IS ARRAY (0 TO TAILLE_ROM) OF std_logic_vector(31 DOWNTO 0);
	
	--Mettre � jour la Rom avec le code machine g�n�r� avec MARS et valid� par le charg� de laboratoire
  CONSTANT Rom : romtype := (
    0  => x"20030001",
    1  => x"20670005",
    2  => x"00672824",
    3  => x"00a71022",
    4  => x"0043202a",
    5  => x"10a30006",
    6  => x"aca22004",
    7  => x"00e3102a",
    8  => x"ac63205f",
    9  => x"8c452060",
    10 => x"00a33820",
    11 => x"08000005",
    12 => x"8ce4205e",
    13 => x"8ca32003",
    14 => x"00652025",
    15 => x"8ce22002",
    16 => x"00a7182a",
    17 => x"00a23824",
    18 => x"20620003",
	 19 => x"1065ffec"
	);
BEGIN
  PROCESS (adresse)
  BEGIN
    data <= Rom(to_integer(unsigned((adresse))));
  END PROCESS;
END imem_arch;

