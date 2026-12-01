v {xschem version=3.4.7RC file_version=1.2 }
G {}
K {}
V {}
S {}
E {}
N 80 -160 260 -160 { lab=VDD}
N 220 -160 220 -130 { lab=VDD}
N 220 -100 260 -100 { lab=VDD}
N 260 -160 260 -100 { lab=VDD}
N 80 160 260 160 { lab=VSS}
N 220 130 220 160 { lab=VSS}
N 220 100 260 100 { lab=VSS}
N 260 100 260 160 { lab=VSS}
N 80 0 140 0 { lab=in}
N 140 -100 140 100 { lab=in}
N 140 -100 180 -100 { lab=in}
N 140 100 180 100 { lab=in}
N 220 -70 220 70 { lab=out}
N 220 0 320 0 { lab=out}
C {devices/ipin.sym} 80 -160 0 0 {name=p1 lab=VDD}
C {devices/ipin.sym} 80 0 0 0 {name=p2 lab=in}
C {devices/opin.sym} 320 0 0 0 {name=p3 lab=out}
C {devices/ipin.sym} 80 160 0 0 {name=p4 lab=VSS}
C {sky130_fd_pr/pfet_01v8.sym} 200 -100 0 0 {name=Mp
L=0.15
W=0.84
nf=1
mult=1
model=pfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/nfet_01v8.sym} 200 100 0 0 {name=Mn
L=0.15
W=0.42
nf=1
mult=1
model=nfet_01v8
spiceprefix=X
}
