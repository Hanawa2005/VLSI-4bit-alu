v {xschem version=3.4.8RC file_version=1.2}
G {}
K {}
V {}
S {}
E {}
N 40 -160 380 -160 { lab=VDD}
N 200 -160 200 -130 { lab=VDD}
N 200 -100 240 -100 { lab=VDD}
N 240 -160 240 -100 { lab=VDD}
N 340 -160 340 -130 { lab=VDD}
N 340 -100 380 -100 { lab=VDD}
N 380 -160 380 -100 { lab=VDD}
N 40 260 320 260 { lab=GND}
N 260 230 260 260 { lab=GND}
N 260 200 320 200 { lab=GND}
N 320 80 320 260 { lab=GND}
N 260 80 320 80 { lab=GND}
N 260 110 260 170 { lab=n_mid}
N 200 -70 340 -70 { lab=Y}
N 260 -70 260 50 { lab=Y}
N 260 -10 420 -10 { lab=Y}
N 40 -100 160 -100 { lab=A}
N 100 -100 100 80 { lab=A}
N 100 80 220 80 { lab=A}
N 40 200 220 200 { lab=B}
N 80 -40 80 200 { lab=B}
N 80 -40 300 -40 { lab=B}
N 300 -100 300 -40 { lab=B}
C {devices/iopin.sym} 40 -160 0 0 {name=p1 lab=VDD}
C {devices/ipin.sym} 40 -100 0 0 {name=p2 lab=A}
C {devices/ipin.sym} 40 200 0 0 {name=p3 lab=B}
C {devices/opin.sym} 420 -10 0 0 {name=p4 lab=Y}
C {devices/iopin.sym} 40 260 0 0 {name=p5 lab=GND}
C {sky130_fd_pr/pfet_01v8.sym} 180 -100 0 0 {name=Mp1
L=0.15
W=0.84
nf=1
mult=1
model=pfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/pfet_01v8.sym} 320 -100 0 0 {name=Mp2
L=0.15
W=0.84
nf=1
mult=1
model=pfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/nfet_01v8.sym} 240 80 0 0 {name=Mn1
L=0.15
W=0.42
nf=1
mult=1
model=nfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/nfet_01v8.sym} 240 200 0 0 {name=Mn2
L=0.15
W=0.42
nf=1
mult=1
model=nfet_01v8
spiceprefix=X
}
