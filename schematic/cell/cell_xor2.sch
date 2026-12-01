v {xschem version=3.4.8RC file_version=1.2}
G {}
K {}
V {}
S {}
E {}
N 0 -200 540 -200 { lab=VDD}
N 140 -200 140 -50 { lab=VDD}
N 320 -200 320 -150 { lab=VDD}
N 320 50 470 50 { lab=VDD}
N 470 -200 470 50 { lab=VDD}
N 540 -200 540 -50 { lab=VDD}
N 0 200 540 200 { lab=GND}
N 140 50 140 200 { lab=GND}
N 210 -50 320 -50 { lab=GND}
N 210 -50 210 200 { lab=GND}
N 320 150 320 200 { lab=GND}
N 540 50 540 200 { lab=GND}
N 0 -20 100 -20 { lab=A}
N 40 -120 40 -20 { lab=A}
N 40 -120 280 -120 { lab=A}
N 0 20 100 20 { lab=B}
N 40 20 40 120 { lab=B}
N 40 120 280 120 { lab=B}
N 220 0 250 0 { lab=n1}
N 250 -80 250 80 { lab=n1}
N 250 -80 280 -80 { lab=n1}
N 250 80 280 80 { lab=n1}
N 400 -100 430 -100 { lab=n2}
N 430 -100 430 -20 { lab=n2}
N 430 -20 500 -20 { lab=n2}
N 400 100 430 100 { lab=n3}
N 430 20 430 100 { lab=n3}
N 430 20 500 20 { lab=n3}
N 620 0 680 0 { lab=Y}
C {devices/iopin.sym} 0 -200 0 0 {name=p1 lab=VDD}
C {devices/ipin.sym} 0 -20 0 0 {name=p2 lab=A}
C {devices/ipin.sym} 0 20 0 0 {name=p3 lab=B}
C {devices/opin.sym} 680 0 0 0 {name=p4 lab=Y}
C {devices/iopin.sym} 0 200 0 0 {name=p5 lab=GND}
C {cell/cell_nand2.sym} 160 0 0 0 {name=X1}
C {cell/cell_nand2.sym} 340 -100 0 0 {name=X2}
C {cell/cell_nand2.sym} 340 100 0 0 {name=X3}
C {cell/cell_nand2.sym} 560 0 0 0 {name=X4}
