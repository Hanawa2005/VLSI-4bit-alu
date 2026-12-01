v {xschem version=3.4.8RC file_version=1.2}
G {}
K {}
V {}
S {}
E {}
C {devices/ipin.sym} -200 -360 0 0 {name=p_a0 lab=A0}
C {devices/ipin.sym} -200 -320 0 0 {name=p_a1 lab=A1}
C {devices/ipin.sym} -200 -280 0 0 {name=p_a2 lab=A2}
C {devices/ipin.sym} -200 -240 0 0 {name=p_a3 lab=A3}
C {devices/ipin.sym} -200 -200 0 0 {name=p_b0 lab=B0}
C {devices/ipin.sym} -200 -160 0 0 {name=p_b1 lab=B1}
C {devices/ipin.sym} -200 -120 0 0 {name=p_b2 lab=B2}
C {devices/ipin.sym} -200 -80 0 0 {name=p_b3 lab=B3}
C {devices/ipin.sym} -200 -40 0 0 {name=p_s0 lab=S0}
C {devices/ipin.sym} -200 0 0 0 {name=p_s1 lab=S1}
C {devices/ipin.sym} -200 40 0 0 {name=p_s2 lab=S2}
C {devices/opin.sym} 1300 -120 0 0 {name=p_res0 lab=Result0}
C {devices/opin.sym} 1300 -80 0 0 {name=p_res1 lab=Result1}
C {devices/opin.sym} 1300 -40 0 0 {name=p_res2 lab=Result2}
C {devices/opin.sym} 1300 0 0 0 {name=p_res3 lab=Result3}
C {devices/opin.sym} 1300 40 0 0 {name=p_cout lab=Cout}
C {devices/iopin.sym} -200 -440 0 0 {name=p_vdd lab=VDD}
C {devices/iopin.sym} -200 -400 0 0 {name=p_gnd lab=GND}

C {cell/cell_inv.sym} 100 -300 0 0 {name=Xinv_s0}
C {devices/lab_pin.sym} 40 -300 0 0 {name=l_is0_a lab=S0}
C {devices/lab_pin.sym} 160 -300 0 0 {name=l_is0_y lab=S0B}
C {devices/lab_pin.sym} 100 -340 0 0 {name=l_is0_vdd lab=VDD}
C {devices/lab_pin.sym} 100 -260 0 0 {name=l_is0_gnd lab=GND}

C {cell/cell_inv.sym} 100 -160 0 0 {name=Xinv_s1}
C {devices/lab_pin.sym} 40 -160 0 0 {name=l_is1_a lab=S1}
C {devices/lab_pin.sym} 160 -160 0 0 {name=l_is1_y lab=S1B}
C {devices/lab_pin.sym} 100 -200 0 0 {name=l_is1_vdd lab=VDD}
C {devices/lab_pin.sym} 100 -120 0 0 {name=l_is1_gnd lab=GND}

C {cell/cell_inv.sym} 100 -20 0 0 {name=Xinv_s2}
C {devices/lab_pin.sym} 40 -20 0 0 {name=l_is2_a lab=S2}
C {devices/lab_pin.sym} 160 -20 0 0 {name=l_is2_y lab=S2B}
C {devices/lab_pin.sym} 100 -60 0 0 {name=l_is2_vdd lab=VDD}
C {devices/lab_pin.sym} 100 20 0 0 {name=l_is2_gnd lab=GND}

C {slice/slice_alu1b.sym} 450 -400 0 0 {name=Xslice0}
C {devices/lab_pin.sym} 350 -520 0 0 {name=l_sl0_a lab=A0}
C {devices/lab_pin.sym} 350 -500 0 0 {name=l_sl0_b lab=B0}
C {devices/lab_pin.sym} 350 -480 0 0 {name=l_sl0_cin lab=S0}
C {devices/lab_pin.sym} 350 -440 0 0 {name=l_sl0_aprev lab=GND}
C {devices/lab_pin.sym} 350 -420 0 0 {name=l_sl0_anext lab=A1}
C {devices/lab_pin.sym} 350 -380 0 0 {name=l_sl0_s0 lab=S0}
C {devices/lab_pin.sym} 350 -360 0 0 {name=l_sl0_s1 lab=S1}
C {devices/lab_pin.sym} 350 -340 0 0 {name=l_sl0_s2 lab=S2}
C {devices/lab_pin.sym} 350 -320 0 0 {name=l_sl0_s0b lab=S0B}
C {devices/lab_pin.sym} 350 -300 0 0 {name=l_sl0_s1b lab=S1B}
C {devices/lab_pin.sym} 350 -280 0 0 {name=l_sl0_s2b lab=S2B}
C {devices/lab_pin.sym} 550 -440 0 0 {name=l_sl0_res lab=Result0}
C {devices/lab_pin.sym} 550 -360 0 0 {name=l_sl0_cout lab=c1}
C {devices/lab_pin.sym} 450 -560 0 0 {name=l_sl0_vdd lab=VDD}
C {devices/lab_pin.sym} 450 -240 0 0 {name=l_sl0_gnd lab=GND}

C {slice/slice_alu1b.sym} 450 0 0 0 {name=Xslice1}
C {devices/lab_pin.sym} 350 -120 0 0 {name=l_sl1_a lab=A1}
C {devices/lab_pin.sym} 350 -100 0 0 {name=l_sl1_b lab=B1}
C {devices/lab_pin.sym} 350 -80 0 0 {name=l_sl1_cin lab=c1}
C {devices/lab_pin.sym} 350 -40 0 0 {name=l_sl1_aprev lab=A0}
C {devices/lab_pin.sym} 350 -20 0 0 {name=l_sl1_anext lab=A2}
C {devices/lab_pin.sym} 350 20 0 0 {name=l_sl1_s0 lab=S0}
C {devices/lab_pin.sym} 350 40 0 0 {name=l_sl1_s1 lab=S1}
C {devices/lab_pin.sym} 350 60 0 0 {name=l_sl1_s2 lab=S2}
C {devices/lab_pin.sym} 350 80 0 0 {name=l_sl1_s0b lab=S0B}
C {devices/lab_pin.sym} 350 100 0 0 {name=l_sl1_s1b lab=S1B}
C {devices/lab_pin.sym} 350 120 0 0 {name=l_sl1_s2b lab=S2B}
C {devices/lab_pin.sym} 550 -40 0 0 {name=l_sl1_res lab=Result1}
C {devices/lab_pin.sym} 550 40 0 0 {name=l_sl1_cout lab=c2}
C {devices/lab_pin.sym} 450 -160 0 0 {name=l_sl1_vdd lab=VDD}
C {devices/lab_pin.sym} 450 160 0 0 {name=l_sl1_gnd lab=GND}

C {slice/slice_alu1b.sym} 450 400 0 0 {name=Xslice2}
C {devices/lab_pin.sym} 350 280 0 0 {name=l_sl2_a lab=A2}
C {devices/lab_pin.sym} 350 300 0 0 {name=l_sl2_b lab=B2}
C {devices/lab_pin.sym} 350 320 0 0 {name=l_sl2_cin lab=c2}
C {devices/lab_pin.sym} 350 360 0 0 {name=l_sl2_aprev lab=A1}
C {devices/lab_pin.sym} 350 380 0 0 {name=l_sl2_anext lab=A3}
C {devices/lab_pin.sym} 350 420 0 0 {name=l_sl2_s0 lab=S0}
C {devices/lab_pin.sym} 350 440 0 0 {name=l_sl2_s1 lab=S1}
C {devices/lab_pin.sym} 350 460 0 0 {name=l_sl2_s2 lab=S2}
C {devices/lab_pin.sym} 350 480 0 0 {name=l_sl2_s0b lab=S0B}
C {devices/lab_pin.sym} 350 500 0 0 {name=l_sl2_s1b lab=S1B}
C {devices/lab_pin.sym} 350 520 0 0 {name=l_sl2_s2b lab=S2B}
C {devices/lab_pin.sym} 550 360 0 0 {name=l_sl2_res lab=Result2}
C {devices/lab_pin.sym} 550 440 0 0 {name=l_sl2_cout lab=c3}
C {devices/lab_pin.sym} 450 240 0 0 {name=l_sl2_vdd lab=VDD}
C {devices/lab_pin.sym} 450 560 0 0 {name=l_sl2_gnd lab=GND}

C {slice/slice_alu1b.sym} 450 800 0 0 {name=Xslice3}
C {devices/lab_pin.sym} 350 680 0 0 {name=l_sl3_a lab=A3}
C {devices/lab_pin.sym} 350 700 0 0 {name=l_sl3_b lab=B3}
C {devices/lab_pin.sym} 350 720 0 0 {name=l_sl3_cin lab=c3}
C {devices/lab_pin.sym} 350 760 0 0 {name=l_sl3_aprev lab=A2}
C {devices/lab_pin.sym} 350 780 0 0 {name=l_sl3_anext lab=GND}
C {devices/lab_pin.sym} 350 820 0 0 {name=l_sl3_s0 lab=S0}
C {devices/lab_pin.sym} 350 840 0 0 {name=l_sl3_s1 lab=S1}
C {devices/lab_pin.sym} 350 860 0 0 {name=l_sl3_s2 lab=S2}
C {devices/lab_pin.sym} 350 880 0 0 {name=l_sl3_s0b lab=S0B}
C {devices/lab_pin.sym} 350 900 0 0 {name=l_sl3_s1b lab=S1B}
C {devices/lab_pin.sym} 350 920 0 0 {name=l_sl3_s2b lab=S2B}
C {devices/lab_pin.sym} 550 760 0 0 {name=l_sl3_res lab=Result3}
C {devices/lab_pin.sym} 550 840 0 0 {name=l_sl3_cout lab=cout_raw}
C {devices/lab_pin.sym} 450 640 0 0 {name=l_sl3_vdd lab=VDD}
C {devices/lab_pin.sym} 450 960 0 0 {name=l_sl3_gnd lab=GND}

C {cell/cell_nor2.sym} 800 700 0 0 {name=Xnor_en}
C {devices/lab_pin.sym} 740 680 0 0 {name=l_ne_a lab=S2}
C {devices/lab_pin.sym} 740 720 0 0 {name=l_ne_b lab=S1}
C {devices/lab_pin.sym} 860 700 0 0 {name=l_ne_y lab=en_arith}
C {devices/lab_pin.sym} 780 650 0 0 {name=l_ne_vdd lab=VDD}
C {devices/lab_pin.sym} 780 750 0 0 {name=l_ne_gnd lab=GND}

C {cell/cell_nand2.sym} 960 800 0 0 {name=Xnand_cout}
C {devices/lab_pin.sym} 900 780 0 0 {name=l_nc_a lab=cout_raw}
C {devices/lab_pin.sym} 900 820 0 0 {name=l_nc_b lab=en_arith}
C {devices/lab_pin.sym} 1020 800 0 0 {name=l_nc_y lab=cout_n}
C {devices/lab_pin.sym} 940 750 0 0 {name=l_nc_vdd lab=VDD}
C {devices/lab_pin.sym} 940 850 0 0 {name=l_nc_gnd lab=GND}

C {cell/cell_inv.sym} 1120 800 0 0 {name=Xinv_cout}
C {devices/lab_pin.sym} 1060 800 0 0 {name=l_ic_a lab=cout_n}
C {devices/lab_pin.sym} 1180 800 0 0 {name=l_ic_y lab=Cout}
C {devices/lab_pin.sym} 1120 760 0 0 {name=l_ic_vdd lab=VDD}
C {devices/lab_pin.sym} 1120 840 0 0 {name=l_ic_gnd lab=GND}
