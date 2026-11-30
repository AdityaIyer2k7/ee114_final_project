* EE114 Final Project - OTA (telescopic cascode, NMOS input)
*
* Topology: NMOS diff cascodes + resistor-biased PMOS mirror

.inc '/afs/ir.stanford.edu/class/ee114/hspice/ee114_hspice.sp'

.param wnr1=5u   lnr1=1u     $ reference 10uA
.param wnr2=3u   lnr2=2u     $ reference driven Vth+2Vov
.param wnr3=15u  lnr3=1u     $ 3x mirror 30uA
.param wni=28u   lni=2u      $ input pair 15uA each into tail
.param wnc=10u   lnc=1u      $ NMOS cascodes
.param wpm=20u   lpm=1u      $ PMOS mirror
.param wpc=20u   lpc=1u      $ PMOS cascodes
.param rpc=20k               $ PMOS mirror bias resistor: I*R ~0.32 V = Vsd of MPm1/MPm2
.param cff=6.7p              $ supply feed-forward cap (VDD -> cascode node)

.subckt ota inp inn out cmp vdd gnd
* Reference / bias stack (single 10 uA branch)
Il1  vdd  vgnc 10u
MNr2 vgnc vgnc vgnr gnd nmos114 w='wnr2' l='lnr2' $ Vth + 2*Vov_10uA 
MNr1 vgnr vgnr gnd  gnd nmos114 w='wnr1' l='lnr1' $ Vov_10uA

* Tail
MNr3 vdni vgnr gnd  gnd nmos114 w='wnr3' l='lnr3'

* Input pair; inp line to diode-PMOS, inn line to output
MNi1 vsnc1 inp vdni gnd nmos114 w='wni' l='lni'
MNi2 cmp   inn vdni gnd nmos114 w='wni' l='lni'

* NMOS cascodes
MNc1 vgpc vgnc vsnc1 gnd nmos114 w='wnc' l='lnc'
MNc2 out  vgnc cmp   gnd nmos114 w='wnc' l='lnc'

* PMOS cascode mirror (diode side)
Rpc  vgpm  vgpc 'rpc'
MPm1 vdpm1 vgpm vdd   vdd   pmos114 w='wpm' l='lpm'
MPc1 vgpm  vgpc vdpm1 vdpm1 pmos114 w='wpc' l='lpc'

* PMOS cascode mirror (output side)
MPm2 vdpm2 vgpm vdd   vdd   pmos114 w='wpm' l='lpm'
MPc2 out   vgpc vdpm2 vdpm2 pmos114 w='wpc' l='lpc'

Cff  vdd cmp 'cff'

* Xprot vgnr inp out vdd gnd protection wref=4u lref=5u
.ends ota



.subckt protection vref2u vfb out vdd gnd wref=2u lref=1u
MPr4 vpr4 vpr4    vdd  vdd  pmos114 w=2u     l=3u
MPr3 vpr3 vpr3    vpr4 vpr4 pmos114 w=2u     l=3u
MPr2 vpr2 vpr2    vpr3 vpr3 pmos114 w=2u     l=3u
MPr1 vpr1 vpr1    vpr2 vpr2 pmos114 w=2u     l=10u
MNr1 vpr1 vref2u  gnd  gnd nmos114 w='wref' l='lref'
.connect vgpr vpr2
.connect vgnr vpr1
* vgpr is 2.246V, vgnr is 0.934V

* Pull low side
MPlo vgnlo vfb   vgpr vgpr pmos114 w=9u  l=1u
MNlo out   vgnlo gnd  gnd  nmos114 w=28u l=1u
MNrL vgnlo vgnlo gnd  gnd  nmos114 w=2u  l=4u

* Pull high side
MNhi vgphi vfb   vgnr  gnd nmos114 w=9u  l=2u
MPhi out   vgphi vdd   vdd pmos114 w=56u l=1u
MPrL vgphi vgphi vdd   vdd pmos114 w=2u  l=2u

.ends protection



.end

