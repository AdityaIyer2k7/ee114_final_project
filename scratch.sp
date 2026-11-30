* Scratch experiment

.inc '/afs/ir.stanford.edu/class/ee114/hspice/ee114_hspice.sp'

Vdd vdd 0 5
Vfb vfb 0 1.65
V2u v2u 0 0.7



.subckt protection vref2u vfb out vdd gnd wref=2u lref=1u
MPr4 vpr4 vpr4    vdd  vdd  pmos114 w=2u     l=3u
MPr3 vpr3 vpr3    vpr4 vpr4 pmos114 w=2u     l=3u
MPr2 vpr2 vpr2    vpr3 vpr3 pmos114 w=2u     l=3u
MPr1 vpr1 vpr1    vpr2 vpr2 pmos114 w=2u     l=2u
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

IhiZn vhiZn 0 -50u
XhiZn v2u   vfb vhiZn vdd 0 protection

IhiZp vhiZp 0 50u
XhiZp v2u   vfb vhiZp vdd 0 protection

Vmid  vmid 0    1.65
Rload vloZ vmid 100k
XloZ  v2u  vfb  vloZ vdd 0 protection

.op
.dc Vfb 0 3.3 0.01
.probe DC V(vhiZn) I(IhiZn) I(Rload) V(vloZ)

.option post nomod

.end

