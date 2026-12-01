v {xschem version=3.4.8RC file_version=1.2}
G {}
K {}
V {}
S {}
E {}
N 40 -260 320 -260 { lab=VDD}
N 260 -260 260 -230 { lab=VDD}
N 260 -200 320 -200 { lab=VDD}
N 320 -260 320 -80 { lab=VDD}
N 260 -80 320 -80 { lab=VDD}
N 260 -170 260 -110 { lab=p_mid}
N 40 160 380 160 { lab=GND}
N 200 130 200 160 { lab=GND}
N 200 100 240 100 { lab=GND}
N 240 100 240 160 { lab=GND}
N 340 130 340 160 { lab=GND}
N 340 100 380 100 { lab=GND}
N 380 100 380 160 { lab=GND}
N 200 70 340 70 { lab=Y}
N 260 -50 260 70 { lab=Y}
N 260 10 420 10 { lab=Y}
N 40 -200 220 -200 { lab=A}
N 80 -200 80 100 { lab=A}
N 80 100 160 100 { lab=A}
N 40 -80 220 -80 { lab=B}
N 120 -80 120 40 { lab=B}
N 120 40 280 40 { lab=B}
N 280 40 280 100 { lab=B}
N 280 100 300 100 { lab=B}
C {devices/iopin.sym} 40 -260 0 0 {name=p1 lab=VDD}
C {devices/ipin.sym} 40 -200 0 0 {name=p2 lab=A}
C {devices/ipin.sym} 40 -80 0 0 {name=p3 lab=B}
C {devices/opin.sym} 420 10 0 0 {name=p4 lab=Y}
C {devices/iopin.sym} 40 160 0 0 {name=p5 lab=GND}
C {sky130_fd_pr/pfet_01v8.sym} 240 -200 0 0 {name=Mp1
L=0.15
W=0.84
nf=1
mult=1
model=pfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/pfet_01v8.sym} 240 -80 0 0 {name=Mp2
L=0.15
W=0.84
nf=1
mult=1
model=pfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/nfet_01v8.sym} 180 100 0 0 {name=Mn1
L=0.15
W=0.42
nf=1
mult=1
model=nfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/nfet_01v8.sym} 320 100 0 0 {name=Mn2
L=0.15
W=0.42
nf=1
mult=1
model=nfet_01v8
spiceprefix=X
}
