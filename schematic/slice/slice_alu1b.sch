v {xschem version=3.4.8RC file_version=1.2}
G {}
K {}
V {}
S {}
E {}
C {devices/iopin.sym} -200 -400 0 0 {name=p_vdd lab=VDD}
C {devices/iopin.sym} -200 -360 0 0 {name=p_gnd lab=GND}
C {devices/ipin.sym} -200 -320 0 0 {name=p_a lab=A}
C {devices/ipin.sym} -200 -280 0 0 {name=p_b lab=B}
C {devices/ipin.sym} -200 -240 0 0 {name=p_cin lab=Cin}
C {devices/ipin.sym} -200 -200 0 0 {name=p_aprev lab=A_prev}
C {devices/ipin.sym} -200 -160 0 0 {name=p_anext lab=A_next}
C {devices/ipin.sym} -200 -120 0 0 {name=p_s0 lab=S0}
C {devices/ipin.sym} -200 -80 0 0 {name=p_s1 lab=S1}
C {devices/ipin.sym} -200 -40 0 0 {name=p_s2 lab=S2}
C {devices/ipin.sym} -200 0 0 0 {name=p_s0b lab=S0B}
C {devices/ipin.sym} -200 40 0 0 {name=p_s1b lab=S1B}
C {devices/ipin.sym} -200 80 0 0 {name=p_s2b lab=S2B}
C {devices/opin.sym} 1660 -30 0 0 {name=p_res lab=Result}
C {devices/opin.sym} 560 -280 0 0 {name=p_cout lab=Cout}

C {cell/cell_xor2.sym} 200 -300 0 0 {name=Xxor_b}
C {devices/lab_pin.sym} 140 -320 0 0 {name=l1 lab=B}
C {devices/lab_pin.sym} 140 -280 0 0 {name=l2 lab=S0}
C {devices/lab_pin.sym} 260 -300 0 0 {name=l3 lab=B_mod}
C {devices/lab_pin.sym} 180 -350 0 0 {name=l4 lab=VDD}
C {devices/lab_pin.sym} 180 -250 0 0 {name=l5 lab=GND}

C {cell/cell_fa.sym} 440 -300 0 0 {name=Xfa}
C {devices/lab_pin.sym} 380 -320 0 0 {name=l6 lab=A}
C {devices/lab_pin.sym} 380 -300 0 0 {name=l7 lab=B_mod}
C {devices/lab_pin.sym} 380 -280 0 0 {name=l8 lab=Cin}
C {devices/lab_pin.sym} 500 -320 0 0 {name=l9 lab=sum_i}
C {devices/lab_pin.sym} 500 -280 0 0 {name=l10 lab=Cout}
C {devices/lab_pin.sym} 440 -360 0 0 {name=l11 lab=VDD}
C {devices/lab_pin.sym} 440 -240 0 0 {name=l12 lab=GND}
N 500 -280 560 -280 { lab=Cout}

C {cell/cell_nand2.sym} 200 -120 0 0 {name=Xnand_and}
C {devices/lab_pin.sym} 140 -140 0 0 {name=l13 lab=A}
C {devices/lab_pin.sym} 140 -100 0 0 {name=l14 lab=B}
C {devices/lab_pin.sym} 260 -120 0 0 {name=l15 lab=and_n}
C {devices/lab_pin.sym} 180 -170 0 0 {name=l16 lab=VDD}
C {devices/lab_pin.sym} 180 -70 0 0 {name=l17 lab=GND}

C {cell/cell_inv.sym} 440 -120 0 0 {name=Xinv_and}
C {devices/lab_pin.sym} 380 -120 0 0 {name=l18 lab=and_n}
C {devices/lab_pin.sym} 500 -120 0 0 {name=l19 lab=y_and}
C {devices/lab_pin.sym} 440 -160 0 0 {name=l20 lab=VDD}
C {devices/lab_pin.sym} 440 -80 0 0 {name=l21 lab=GND}

C {cell/cell_nor2.sym} 200 60 0 0 {name=Xnor_or}
C {devices/lab_pin.sym} 140 40 0 0 {name=l22 lab=A}
C {devices/lab_pin.sym} 140 80 0 0 {name=l23 lab=B}
C {devices/lab_pin.sym} 260 60 0 0 {name=l24 lab=or_n}
C {devices/lab_pin.sym} 180 10 0 0 {name=l25 lab=VDD}
C {devices/lab_pin.sym} 180 110 0 0 {name=l26 lab=GND}

C {cell/cell_inv.sym} 440 60 0 0 {name=Xinv_or}
C {devices/lab_pin.sym} 380 60 0 0 {name=l27 lab=or_n}
C {devices/lab_pin.sym} 500 60 0 0 {name=l28 lab=y_or}
C {devices/lab_pin.sym} 440 20 0 0 {name=l29 lab=VDD}
C {devices/lab_pin.sym} 440 100 0 0 {name=l30 lab=GND}

C {cell/cell_xor2.sym} 200 240 0 0 {name=Xxor_log}
C {devices/lab_pin.sym} 140 220 0 0 {name=l31 lab=A}
C {devices/lab_pin.sym} 140 260 0 0 {name=l32 lab=B}
C {devices/lab_pin.sym} 260 240 0 0 {name=l33 lab=y_xor}
C {devices/lab_pin.sym} 180 190 0 0 {name=l34 lab=VDD}
C {devices/lab_pin.sym} 180 290 0 0 {name=l35 lab=GND}

C {cell/cell_inv.sym} 440 240 0 0 {name=Xinv_not}
C {devices/lab_pin.sym} 380 240 0 0 {name=l36 lab=A}
C {devices/lab_pin.sym} 500 240 0 0 {name=l37 lab=y_not}
C {devices/lab_pin.sym} 440 200 0 0 {name=l38 lab=VDD}
C {devices/lab_pin.sym} 440 280 0 0 {name=l39 lab=GND}

C {cell/cell_mux2.sym} 700 -120 0 0 {name=Xmux_01}
C {devices/lab_pin.sym} 640 -140 0 0 {name=l40 lab=y_and}
C {devices/lab_pin.sym} 640 -100 0 0 {name=l41 lab=y_or}
C {devices/lab_pin.sym} 700 -60 0 0 {name=l42 lab=S0}
C {devices/lab_pin.sym} 720 -60 0 0 {name=l43 lab=S0B}
C {devices/lab_pin.sym} 760 -120 0 0 {name=l44 lab=m0_1}
C {devices/lab_pin.sym} 700 -180 0 0 {name=l45 lab=VDD}
C {devices/lab_pin.sym} 680 -60 0 0 {name=l46 lab=GND}

C {cell/cell_mux2.sym} 700 60 0 0 {name=Xmux_10}
C {devices/lab_pin.sym} 640 40 0 0 {name=l47 lab=y_xor}
C {devices/lab_pin.sym} 640 80 0 0 {name=l48 lab=y_not}
C {devices/lab_pin.sym} 700 120 0 0 {name=l49 lab=S0}
C {devices/lab_pin.sym} 720 120 0 0 {name=l50 lab=S0B}
C {devices/lab_pin.sym} 760 60 0 0 {name=l51 lab=m0_2}
C {devices/lab_pin.sym} 700 0 0 0 {name=l52 lab=VDD}
C {devices/lab_pin.sym} 680 120 0 0 {name=l53 lab=GND}

C {cell/cell_mux2.sym} 700 240 0 0 {name=Xmux_11}
C {devices/lab_pin.sym} 640 220 0 0 {name=l54 lab=A_prev}
C {devices/lab_pin.sym} 640 260 0 0 {name=l55 lab=A_next}
C {devices/lab_pin.sym} 700 300 0 0 {name=l56 lab=S0}
C {devices/lab_pin.sym} 720 300 0 0 {name=l57 lab=S0B}
C {devices/lab_pin.sym} 760 240 0 0 {name=l58 lab=m0_3}
C {devices/lab_pin.sym} 700 180 0 0 {name=l59 lab=VDD}
C {devices/lab_pin.sym} 680 300 0 0 {name=l60 lab=GND}

C {cell/cell_mux2.sym} 920 -180 0 0 {name=Xmux_l2_0}
C {devices/lab_pin.sym} 860 -200 0 0 {name=l61 lab=sum_i}
C {devices/lab_pin.sym} 860 -160 0 0 {name=l62 lab=m0_1}
C {devices/lab_pin.sym} 920 -120 0 0 {name=l63 lab=S1}
C {devices/lab_pin.sym} 940 -120 0 0 {name=l64 lab=S1B}
C {devices/lab_pin.sym} 980 -180 0 0 {name=l65 lab=m1_0}
C {devices/lab_pin.sym} 920 -240 0 0 {name=l66 lab=VDD}
C {devices/lab_pin.sym} 900 -120 0 0 {name=l67 lab=GND}

C {cell/cell_mux2.sym} 920 120 0 0 {name=Xmux_l2_1}
C {devices/lab_pin.sym} 860 100 0 0 {name=l68 lab=m0_2}
C {devices/lab_pin.sym} 860 140 0 0 {name=l69 lab=m0_3}
C {devices/lab_pin.sym} 920 180 0 0 {name=l70 lab=S1}
C {devices/lab_pin.sym} 940 180 0 0 {name=l71 lab=S1B}
C {devices/lab_pin.sym} 980 120 0 0 {name=l72 lab=m1_1}
C {devices/lab_pin.sym} 920 60 0 0 {name=l73 lab=VDD}
C {devices/lab_pin.sym} 900 180 0 0 {name=l74 lab=GND}

C {cell/cell_mux2.sym} 1140 -30 0 0 {name=Xmux_l3}
C {devices/lab_pin.sym} 1080 -50 0 0 {name=l75 lab=m1_0}
C {devices/lab_pin.sym} 1080 -10 0 0 {name=l76 lab=m1_1}
C {devices/lab_pin.sym} 1140 30 0 0 {name=l77 lab=S2}
C {devices/lab_pin.sym} 1160 30 0 0 {name=l78 lab=S2B}
C {devices/lab_pin.sym} 1200 -30 0 0 {name=l79 lab=mux_out}
C {devices/lab_pin.sym} 1140 -90 0 0 {name=l80 lab=VDD}
C {devices/lab_pin.sym} 1120 30 0 0 {name=l81 lab=GND}

C {cell/cell_inv.sym} 1340 -30 0 0 {name=Xbuf1}
C {devices/lab_pin.sym} 1280 -30 0 0 {name=l82 lab=mux_out}
C {devices/lab_pin.sym} 1400 -30 0 0 {name=l83 lab=buf_n}
C {devices/lab_pin.sym} 1340 -70 0 0 {name=l84 lab=VDD}
C {devices/lab_pin.sym} 1340 10 0 0 {name=l85 lab=GND}

C {cell/cell_inv.sym} 1520 -30 0 0 {name=Xbuf2}
C {devices/lab_pin.sym} 1460 -30 0 0 {name=l86 lab=buf_n}
C {devices/lab_pin.sym} 1520 -70 0 0 {name=l87 lab=VDD}
C {devices/lab_pin.sym} 1520 10 0 0 {name=l88 lab=GND}
N 1580 -30 1660 -30 { lab=Result}
