* EE114 Final Project - OTA (telescopic cascode, NMOS input)
*
* Topology: NMOS diff pair + NMOS cascodes + self-biased (resistor) PMOS
* cascode mirror. Single high-impedance node (out = MP gate), ~100 dB gain.
* The output sits on a VDD-referenced PMOS mirror, so the MP gate tracks VIN.
*
* Ports:  inp  - non-inverting input (connect VFB for a PMOS pass device)
*         inn  - inverting input     (connect VREF)
*         out  - drives the MP gate
*         vdd  - VIN (5 V)
*         gnd  - ground
*         cmp  - low-impedance cascode node (source of MNc2), used for
*                cascode (Ahuja) compensation: cap from cmp to VOUT in ldo.sp
*
* Bias: 10 uA ideal reference -> MNr1 (diode). MNr3 is stacked on top of MNr1
* in the same 10 uA branch to make the NMOS cascode bias for free (no extra IQ).
* MNr2 mirrors 10 uA x (27/8.5) ~= 32 uA into the tail.
*
* Lambda in the EE114 models scales as 0.1/L[um], so L = 2u devices give
* lambda = 0.05 V^-1. Keep L at integer microns.

.inc '/afs/ir.stanford.edu/class/ee114/hspice/ee114_hspice.sp'

* ---------------- sizing parameters (tune these) ----------------
.param wnr1=8.5u lnr1=2u     $ reference diode (10 uA, Vov ~0.30)
.param wnr2=27u  lnr2=2u     $ tail (~32 uA)
.param wnr3=3u   lnr3=2u     $ stacked diode -> cascode gate bias vgnc ~2.0 V
.param wni=29u   lni=2u      $ input pair (16 uA each, Vov ~0.20)
.param wnc=26u   lnc=2u      $ NMOS cascodes (Vov ~0.20)
.param wpm=40u   lpm=2u      $ PMOS mirror (Vov ~0.25)
.param wpc=40u   lpc=2u      $ PMOS cascodes (Vov ~0.25)
.param rpc=20k               $ mirror bias resistor: I*R ~0.32 V = Vsd of MPm1/MPm2
.param cff=6.7p              $ supply feed-forward cap (VDD -> cascode node)

.subckt ota inp inn out cmp vdd gnd
* Reference / bias stack (single 10 uA branch)
Il1  vdd  vgnc 10u
MNr3 vgnc vgnc vgnr gnd nmos114 w='wnr3' l='lnr3'
MNr1 vgnr vgnr gnd  gnd nmos114 w='wnr1' l='lnr1'

* Tail
MNr2 vdni vgnr gnd  gnd nmos114 w='wnr2' l='lnr2'

* Input pair (inp side = mirror diode side, inn side = output side)
MNi1 vsnc1 inp vdni gnd nmos114 w='wni' l='lni'
MNi2 cmp   inn vdni gnd nmos114 w='wni' l='lni'

* NMOS cascodes
MNc1 vgpc vgnc vsnc1 gnd nmos114 w='wnc' l='lnc'
MNc2 out  vgnc cmp   gnd nmos114 w='wnc' l='lnc'

* Self-biased PMOS cascode mirror (diode side)
* vgpm = mirror gate (top of Rpc), vgpc = cascode gate (bottom of Rpc)
Rpc  vgpm  vgpc 'rpc'
MPm1 vdpm1 vgpm vdd   vdd   pmos114 w='wpm' l='lpm'
MPc1 vgpm  vgpc vdpm1 vdpm1 pmos114 w='wpc' l='lpc'

* PMOS cascode mirror (output side)
MPm2 vdpm2 vgpm vdd   vdd   pmos114 w='wpm' l='lpm'
MPc2 out   vgpc vdpm2 vdpm2 pmos114 w='wpc' l='lpc'

* Supply feed-forward: injects VIN ripple through MNc2 into the MP gate to
* cancel the ripple the Miller cap (gate->VOUT) would otherwise couple in.
* PSRR at 1 MHz peaks sharply vs. this value: sweep it in HSPICE.
Cff  vdd cmp 'cff'
.ends ota

* ---------------- usage in ldo.sp ----------------
* .subckt ldo vin vref vfb vout gnd
* Xota  vfb vref gate vin gnd cmp ota
* Mpass vout gate vin vin pmos114 w=1600u l=1u
* Cc    gate vout 6p      $ Miller cap: sets droop/overshoot coupling
* Ca    cmp  vout 1.7p    $ cascode (Ahuja) cap: helps PSRR and droop
* .ends ldo
