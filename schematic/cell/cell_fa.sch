v {xschem version=3.4.8RC file_version=1.2}
G {}
K {}
V {}
S {}
E {}
N 0 -200 620 -200 { lab=VDD}
N 160 -200 160 -150 { lab=VDD}
N 400 -200 400 -150 { lab=VDD}
N 160 50 280 50 { lab=VDD}
N 280 -200 280 50 { lab=VDD}
N 400 50 520 50 { lab=VDD}
N 520 -200 520 50 { lab=VDD}
N 620 -200 620 50 { lab=VDD}
N 0 200 620 200 { lab=GND}
N 160 150 160 200 { lab=GND}
N 400 150 400 200 { lab=GND}
N 620 150 620 200 { lab=GND}
N 160 -50 260 -50 { lab=GND}
N 260 -50 260 200 { lab=GND}
N 400 -50 500 -50 { lab=GND}
N 500 -50 500 200 { lab=GND}
N 0 -120 120 -120 { lab=A}
N 40 -120 40 80 { lab=A}
N 40 80 120 80 { lab=A}
N 0 -80 120 -80 { lab=B}
N 60 -80 60 120 { lab=B}
N 60 120 120 120 { lab=B}
N 0 0 320 0 { lab=Cin}
N 320 -80 320 120 { lab=Cin}
N 320 -80 360 -80 { lab=Cin}
N 320 120 360 120 { lab=Cin}
N 240 -100 300 -100 { lab=p}
N 300 -120 300 80 { lab=p}
N 300 -120 360 -120 { lab=p}
N 300 80 360 80 { lab=p}
N 240 100 240 30 { lab=n_ab}
N 240 30 550 30 { lab=n_ab}
N 550 30 550 80 { lab=n_ab}
N 550 80 580 80 { lab=n_ab}
N 480 100 550 100 { lab=n_pc}
N 550 100 550 120 { lab=n_pc}
N 550 120 580 120 { lab=n_pc}
N 480 -100 760 -100 { lab=Sum}
N 700 100 760 100 { lab=Cout}
C {devices/iopin.sym} 0 -200 0 0 {name=p1 lab=VDD}
C {devices/ipin.sym} 0 -120 0 0 {name=p2 lab=A}
C {devices/ipin.sym} 0 -80 0 0 {name=p3 lab=B}
C {devices/ipin.sym} 0 0 0 0 {name=p4 lab=Cin}
C {devices/opin.sym} 760 -100 0 0 {name=p5 lab=Sum}
C {devices/opin.sym} 760 100 0 0 {name=p6 lab=Cout}
C {devices/iopin.sym} 0 200 0 0 {name=p7 lab=GND}
C {cell/cell_xor2.sym} 180 -100 0 0 {name=Xxor1}
C {cell/cell_xor2.sym} 420 -100 0 0 {name=Xxor2}
C {cell/cell_nand2.sym} 180 100 0 0 {name=Xnand1}
C {cell/cell_nand2.sym} 420 100 0 0 {name=Xnand2}
C {cell/cell_nand2.sym} 640 100 0 0 {name=Xnand3}
