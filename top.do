# 1. Préparation de l'environnement et de la bibliothèque de travail
vlib work

# 2. Compilation des composants dans l'ordre hiérarchique [cite: 108]
# Assurez-vous que les noms de fichiers correspondent exactement à vos fichiers sauvegardés
vcom regfile.vhd ual.vhd datapath.vhd controller.vhd mips.vhd imem.vhd dmem.vhd top.vhd

# 3. Chargement de la simulation pour l'entité TOP [cite: 295]
vsim work.top

# 4. Configuration des signaux selon l'ordre strict de la VÉRIFICATION 3 
# L'ordre requis est : CLK, RESET, PC (9:2), DATAADDRESS, WRITEDATA
add wave -divider "VÉRIFICATION 3"
add wave -color "Yellow" /top/clk
add wave -color "Red"    /top/reset
add wave -hex -label "PC_9_2" /top/u_imem/adresse
add wave -hex -label "DATAADDRESS" /top/AluResult
add wave -hex -label "WRITEDATA"   /top/WriteData

# 5. Surveillance interne optionnelle (Utile pour le débogage)
add wave -divider "Moniteur Interne"
add wave -hex /top/s_Instruction
add wave -hex /top/s_ReadData
# Visualisation du banc de registres pour vérifier les écritures
add wave -hex /top/u_mips/u_datapath/u_regfile/mem

# 6. Configuration de l'horloge : 50 MHz (période de 20ns) [cite: 297, 305]
force -freeze clk 1 0, 0 {10 ns} -r 20 ns

# 7. Phase d'initialisation (Reset) [cite: 298]
# Reset actif à '1' pour initialiser le PC à 0x00000000
force reset 1
run 15 ns
force reset 0

# 8. Exécution du programme MIPS [cite: 299]
# Exécution pendant 1000 ns pour couvrir l'ensemble des instructions de la ROM
run 500 ns

# 9. Ajustement de la fenêtre d'onde
wave zoom full