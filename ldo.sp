* EE114 Final Project - LDO - Aditya Iyer

.inc './ota.sp'

.option post=1 nomod accurate
.temp 27

.param wpass=1600u lpass=1u
.param cc=5.3p ccmp=1.7p rz=500

* Top-level LDO
.subckt ldo vin vref vfb vout gnd
Xota  vfb vref gate cmp vin gnd ota
Mpass vout gate vin vin pmos114 w='wpass' l='lpass'
Rz   gate cz  'rz'
Cc   cz vout  'cc'
Ccmp cmp vout 'ccmp'
.ends ldo
