* EE114 Final Project - OTA - Aditya Iyer

.inc '/afs/ir.stanford.edu/class/ee114/hspice/ee114_hspice.sp'

.subckt ota_ideal inp inn out vdd gnd G=1k Rin=1Meg Cin=1f Cvddout=1f Cgndout=1f
* Ideal OTA with input RC and output Cs to vdd and gnd
G1 out gnd CUR='G * V(inp,inn)'
R1 inp inn 'Rin'
C1 inp inn 'Cin'
C2 vdd out 'Cvddout'
C3 out gnd 'Cgndout'
.ends ota_ideal



.subckt ota inp inn out vdd gnd
* Current mirrors
Il2 vdd vgn 10u
MNr1 vgn vgn gnd gnd nmos114 w=2u l=1u
MNr2 vdni vgn gnd gnd nmos114 w=2u l=1u

* IO lines (each line should pass 5u~6u amps)
MPi1 vgpi1 vgpi1 vdd  vdd pmos114 w=6u l=1u
MNi1 vgpi1 inn   vdni gnd nmos114 w=5u l=2u
MPi2 vgpi2 vgpi2 vdd  vdd pmos114 w=6u l=1u
MNi2 vgpi2 inp   vdni gnd nmos114 w=12u l=2u

* Output lines (output line needs high I, so ref line needs small AR)
MPo1 vdpo1 vgpi1 vdd vdd pmos114 w=4u l=1u
Rsnso1 vdpo1 vgno1 1m
MNo1 vgno1 vgno1 gnd gnd nmos114 w=4u l=3u

MPo2 vdpo2 vgpi2 vdd vdd pmos114 w=18u l=1u
Rsnso2 vdpo2 vdno2 1m
MNo2 vdno2 vgno1 gnd gnd nmos114 w=8u l=1u
.connect vdpo2 out
.ends ota
