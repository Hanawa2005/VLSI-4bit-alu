v {xschem version=3.4.8RC file_version=1.2}
G {}
K {}
V {}
S {}
E {}
N 20 -180 240 -180 { lab=VDD}
N 200 -80 240 -80 { lab=VDD}
N 240 -180 240 80 { lab=VDD}
N 200 80 240 80 { lab=VDD}
N 20 180 380 180 { lab=GND}
N 340 -80 380 -80 { lab=GND}
N 380 -80 380 180 { lab=GND}
N 340 80 380 80 { lab=GND}
N 20 -110 340 -110 { lab=D0}
N 20 110 340 110 { lab=D1}
N 200 -50 340 -50 { lab=Y}
N 200 50 340 50 { lab=Y}
N 260 -50 260 50 { lab=Y}
N 260 0 440 0 { lab=Y}
N 20 -40 100 -40 { lab=S}
N 100 -80 100 -40 { lab=S}
N 100 -80 160 -80 { lab=S}
N 100 -40 100 20 { lab=S}
N 100 20 280 20 { lab=S}
N 280 20 280 80 { lab=S}
N 280 80 300 80 { lab=S}
N 20 40 120 40 { lab=SB}
N 120 40 120 80 { lab=SB}
N 120 80 160 80 { lab=SB}
N 120 -20 120 40 { lab=SB}
N 120 -20 280 -20 { lab=SB}
N 280 -80 280 -20 { lab=SB}
N 280 -80 300 -80 { lab=SB}
C {devices/iopin.sym} 20 -180 0 0 {name=p1 lab=VDD}
C {devices/ipin.sym} 20 -110 0 0 {name=p2 lab=D0}
C {devices/ipin.sym} 20 110 0 0 {name=p3 lab=D1}
C {devices/ipin.sym} 20 -40 0 0 {name=p4 lab=S}
C {devices/ipin.sym} 20 40 0 0 {name=p5 lab=SB}
C {devices/opin.sym} 440 0 0 0 {name=p6 lab=Y}
C {devices/iopin.sym} 20 180 0 0 {name=p7 lab=GND}
C {sky130_fd_pr/pfet_01v8.sym} 180 -80 0 0 {name=Mp0
L=0.15
W=0.84
nf=1
mult=1
model=pfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/nfet_01v8.sym} 320 -80 0 0 {name=Mn0
L=0.15
W=0.42
nf=1
mult=1
model=nfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/pfet_01v8.sym} 180 80 0 0 {name=Mp1
L=0.15
W=0.84
nf=1
mult=1
model=pfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/nfet_01v8.sym} 320 80 0 0 {name=Mn1
L=0.15
W=0.42
nf=1
mult=1
model=nfet_01v8
spiceprefix=X
}
