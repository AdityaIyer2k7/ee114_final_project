* Scratch experiment

.inc '/afs/ir.stanford.edu/class/ee114/hspice/ee114_hspice.sp'

Vsup vdd 0 5



.subckt test1 vdd gnd
Il1 vdp gnd 10u
MP1 vdp vdp vdd vdd pmos114 w=18u l=1u
.ends test1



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
MPo1 vdpo1 vgpi1 vdd vdd pmos114 w=2u l=1u
Rsnso1 vdpo1 vgno1 1m
MNo1 vgno1 vgno1 gnd gnd nmos114 w=2u l=1u

MPo2 vdpo2 vgpi2 vdd vdd pmos114 w=8u l=1u
Rsnso2 vdpo2 vdno2 1m
MNo2 vdno2 vgno1 gnd gnd nmos114 w=8u l=1u
.connect vdpo2 out
.ends ota



Vp inp gnd 1.65
Vn inn gnd 1.65
RL out 0 100k

X1 inp inn out vdd gnd ota

.op
.dc Vp 1 5 0.1
.probe DC I(X1.Rsnso1) I(X1.Rsnso2)

.option post nomod

.end

