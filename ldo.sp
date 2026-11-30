* EE114 Final Project - LDO - Aditya Iyer

.inc './ota.sp'

.option post=1 nomod accurate
.temp 27


* Placeholder values, can delete
.param wpass=800u lpass=1u
.param cc=7.5p rz=.7328k

* Top-level LDO
.subckt ldo vin vref vfb vout gnd
Xota vfb vref gate vin gnd ota_ideal G=14.46u Cout=27.5f Rout=2.9Meg
* Xota vfb vref gate vin gnd ota
Mpass vout gate vin vin pmos114 w='wpass' l='lpass'
Rz gate cz 'rz'
Cc cz vout 'cc'
.ends ldo
