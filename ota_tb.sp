
* EE114 Final Project - OTA Testbench - Aditya Iyer

.inc './ota.sp'

.param vodc=5

.subckt load vout vfb gnd voffset=0 R=10k
V1 vout vfb 'voffset'
R1 vfb gnd R
I1 vfb gnd PULSE(1m 10m 2u 100p 100p 3u 8u)
.ends load

Vdd vddi 0 5
Vac vdd vddi 0 AC 1m
Vref vref 0 1.65

Voln volinn 0 1.65

.param idx=52 idxmax=100
.param ccmp=1.6p
XolhiZ vref volinn volouthiZ float1 vdd 0 ota
XolloZ vref volinn voloutloZ float2 vdd 0 ota
Iol volouthiZ 0 '10u*idx/idxmax'
Vol voloutloZ 0 '5*idx/idxmax'

C1 float1 0 'ccmp'
C2 float2 0 'ccmp'

.op

.dc Voln 0 3.3 0.05 SWEEP idx LIN 'idxmax+1' 0 'idxmax'
.probe DC V(volouthiZ) I(Vol) Gm=deriv('-I(Vol)')

.ac DEC 10 0.1k 10meg SWEEP idx LIN 'idxmax/10+1' 0 'idxmax'
.probe AC VDB(volouthiZ) IDB(Vol)
.meas AC psrr0 MIN vdb(volouthiZ)
.meas AC f3dB when vdb(volouthiZ)='psrr0+3'

.option post=1

.end
