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
MPi1 vgpi1 vgpi1 vdd  vdd pmos114 w=8u l=1u
MNi1 vgpi1 inp   vdni gnd nmos114 w=3u l=1u
MPi2 vgpi2 vgpi2 vdd  vdd pmos114 w=8u l=1u
MNi2 vgpi2 inn   vdni gnd nmos114 w=3u l=1u

* Output lines (output line needs high I, so ref line needs small AR)
MPo1 vdpo1 vgpi1 vdd vdd pmos114 w=8u l=1u
Rsnso1 vdpo1 vgno1 1m
MNo1 vgno1 vgno1 gnd gnd nmos114 w=6u l=1u

MPo2 vdpo2 vgpi2 vdd vdd pmos114 w=8u l=1u
Rsnso2 vdpo2 vdno2 1m
MNo2 vdno2 vgno1 gnd gnd nmos114 w=6u l=1u
.connect vdpo2 out
.ends ota



* TESTING BEYONG THIS POINT



.param vodc=5

.subckt load vout vfb gnd voffset=0 R=10k
V1 vout vfb 'voffset'
R1 vfb gnd R
I1 vfb gnd PULSE(1m 10m 2u 100p 100p 3u 8u)
.ends load

Vdd vddi 0 5
Vac vdd vddi 0
Vref vref 0 1.65

Voln volinn 0 1.65

.param idx=0
XolhiZ vref volinn volouthiZ vdd 0 ota
XolloZ vref volinn voloutloZ vdd 0 ota
Iol volouthiZ 0 '10u*idx/20'
Vol voloutloZ 0 '5*idx/20'

.op
.dc Voln 0 3.3 0.15 SWEEP idx LIN 21 0 20

.option post=1

.end
