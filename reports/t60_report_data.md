# GÓI DỮ LIỆU BÁO CÁO TỔNG HỢP (T60 — REPORT DATA PACKAGE)

- **Dự án:** Thiết kế Full-Custom ALU 4-bit trên công nghệ SkyWater SKY130A (`1.8 V`, 8 phép toán).
- **Nguồn sinh:** `scripts/build_t60_data_package.py` (trích xuất tự động 100% từ các log, CSV, báo cáo gốc đã đạt `PASS` từ T00–T53, T903 và T70–T73; không điền tay số đo).

## 1. Môi trường & Công cụ thực thi
| Hạng mục | Phiên bản / Thông số đo được | Nguồn kiểm chứng |
|---|---|---|
| Docker Container (`IIC-OSIC-TOOLS`) | `2026.04`, `hpretl/iic-osic-tools@sha256:2a37a0e0ed9ed562448e574ec3d5380b4803538f36ba025fc75cc1f9cf937c85` | `STATE.md`, `logs/T00_env_check.log` |
| PDK Công nghệ | SkyWater `sky130A` (`/foss/pdks/sky130A`) | `STATE.md`, `logs/T00_env_check.log` |
| Vẽ mạch nguyên lý (Schematic) | `XSCHEM V3.4.8RC` | `logs/T00_env_check.log` |
| Mô phỏng SPICE (Pre/Post/Corners) | `ngspice-46` | `logs/T00_env_check.log` |
| Thiết kế Layout & DRC & RCX PEX | `Magic 8.3 revision 636` | `logs/T00_env_check.log` |
| Kiểm tra LVS phân cấp | `Netgen 1.5.318` | `logs/T00_env_check.log` |
| Mô phỏng Verilog RTL & GLS | `Icarus Verilog version 14.0 (devel) (s20251012-145-g9b0d46b4-dirty)` | `logs/T70_rtl_exhaustive.log` |
| Bộ kiểm tra tĩnh RTL (có sẵn) | `Verilator 5.046 2026-02-28 rev v5.046` | `logs/T70_rtl_exhaustive.log` |
| Tổng hợp logic tham khảo (T72) | `Yosys 0.64 (git sha1 6d2c445ae, g++ 13.3.0-6ubuntu2~24.04.1 -fPIC -O3)` + `sky130_fd_sc_hd__tt_025C_1v80.lib` | `logs/T70_rtl_exhaustive.log`, `logs/T72_yosys_gls.log` |

## 2. Đặc tả kiến trúc ALU 4-bit (`DECISIONS.md`)
- **Nguồn & Tải:** `VDD = 1.8 V`, `CL = 10 fF` trên `Result[3:0]` & `Cout`, cạnh xung vào `tr = tf = 100 ps`, ngưỡng đo trễ/logic `50% VDD = 0.9 V`.
- **Kích thước transistor cơ sở (`nfet_01v8` / `pfet_01v8`):** `L = 0.15 µm`, `Wn = 0.42 µm`, `Wp = 0.84 µm` (tỉ lệ `Wp/Wn = 2:1`).
- **Kiến trúc phân cấp:** Bit-slice `slice_alu1b` dùng chung bộ cộng `cell_fa` (`B' = B ⊕ S0`, `Cin0 = S0`), cây `MUX 8:1` bằng 6× `cell_mux2` transmission-gate + buffer 2× `cell_inv`, phép dịch `SHL`/`SHR` đi dây giữa các slice (nối `GND` bit biên), `Cout = 0` cho 6 phép không phải `ADD`/`SUB`.

| `S2 S1 S0` | Phép toán | Biểu thức logic / số học | Quy ước `Cout` |
|---|---|---|---|
| `000` | `ADD` | `A + B` | Carry-out của `A + B` |
| `001` | `SUB` | `A + ~B + 1` | Carry-out của `A + ~B + 1` (`1` nếu `A ≥ B`) |
| `010` | `AND` | `A · B` | `0` (gated ở mức top) |
| `011` | `OR` | `A + B (logic OR)` | `0` (gated ở mức top) |
| `100` | `XOR` | `A ⊕ B` | `0` (gated ở mức top) |
| `101` | `NOT` | `~A (không dùng B)` | `0` (gated ở mức top) |
| `110` | `SHL` | `{A[2:0], 0}` | `0` (gated ở mức top) |
| `111` | `SHR` | `{0, A[3:1]}` | `0` (gated ở mức top) |

## 3. Thống kê Layout, Thiết bị, DRC & LVS toàn bộ 8 khối (5 cấp phân cấp)
| Khối (`cell/slice/top`) | Cấp | Kích thước `W × H` (µm) | Diện tích (µm²) | Subcells | PMOS | NMOS | Tổng MOSFET | Ports | DRC (`drc(full)`) | LVS (Netgen) |
|---|---|---|---|---:|---:|---:|---:|---:|---|---|
| `cell_inv` | Cấp 1 (Leaf) | `2.000 × 3.600` | 7.200 | 0 | 1 | 1 | **2** | 4 | `0` lỗi (CLEAN) | `PASS` (`Circuits match uniquely.`) |
| `cell_nand2` | Cấp 1 (Leaf) | `3.000 × 3.600` | 10.800 | 0 | 2 | 2 | **4** | 5 | `0` lỗi (CLEAN) | `PASS` (`Circuits match uniquely.`) |
| `cell_nor2` | Cấp 1 (Leaf) | `3.000 × 3.600` | 10.800 | 0 | 2 | 2 | **4** | 5 | `0` lỗi (CLEAN) | `PASS` (`Circuits match uniquely.`) |
| `cell_mux2` | Cấp 1 (Leaf) | `4.900 × 3.600` | 17.640 | 0 | 2 | 2 | **4** | 7 | `0` lỗi (CLEAN) | `PASS` (`Circuits match uniquely.`) |
| `cell_xor2` | Cấp 2 | `12.000 × 3.600` | 43.200 | 4 | 8 | 8 | **16** | 5 | `0` lỗi (CLEAN) | `PASS` (`Circuits match uniquely.`) |
| `cell_fa` | Cấp 3 | `33.000 × 3.600` | 118.800 | 5 | 22 | 22 | **44** | 7 | `0` lỗi (CLEAN) | `PASS` (`Circuits match uniquely.`) |
| `slice_alu1b` | Cấp 4 (Slice) | `49.000 × 18.950` | 928.550 | 16 | 59 | 59 | **118** | 15 | `0` lỗi (CLEAN) | `PASS` (`Circuits match uniquely.`) |
| `top_alu4` | Cấp 5 (Top) | `53.000 × 100.950` | **5350.350** (core `4684.400`) | 10 | 244 | 244 | **488** | 18 | `0` lỗi (CLEAN) | `PASS` (`Circuits match uniquely.`) |

- **Vùng lõi `top_alu4`:** `[0.000, 49.000] × [3.200, 98.800]` µm = **`49.000 × 95.600` µm (`4684.400` µm²)**; bounding box toàn chip gồm pin ngoại vi = **`53.000 × 100.950` µm (`5350.350` µm²)**; chỉ dùng 4 lớp kim loại (`metal1..metal4`).
- **GDSII Sign-off:** `layout/top/top_alu4.gds` (`82166` bytes, `sha256: 922315f1d07669ee1a061d9aff324af7cf8e1b700d6bbca97d4d1d9dfc795ba1`), xuất đủ 8 cell với `0` lỗi offgrid/CIF.

## 4. Kiểm chứng hồi quy chức năng 8 phép toán (24 vector = 120 bit)
| Phiên bản mô phỏng | Số vector PASS | Số bit PASS | Mức logic `0` đo được (V) | Mức logic `1` đo được (V) | Ngưỡng logic | Log nguồn |
|---|---:|---:|---|---|---|---|
| **Pre-Layout Schematic (T23)** | **24 / 24** (`100.00%`) | **120 / 120** | `0.144 µV – 3.578 µV` | `1.8000 V – 1.8000 V` | `0.90 V` | `logs/T23_ngspice.log` |
| **Post-Layout PEX RCX (T51)** | **24 / 24** (`100.00%`) | **120 / 120** | `1.047 µV – 1.985 µV` | `1.8000 V – 1.8000 V` | `0.90 V` | `logs/T51_pex_regression.log` |

## 5. Kết quả công suất, năng lượng & PDP Pre-Layout (T25, `tt`, `1.8 V`, `27 °C`, `CL = 10 fF`)
### 5.1. Chỉ số tổng hợp kịch bản đường găng (`crit`) và hồi quy 24 vector (`reg`)
| Chỉ số | Giá trị đo | Đơn vị | Kịch bản & File nguồn |
|---|---:|---|---|
| `p_stat_0` (tĩnh `ADD 1111+0000`) | `79.5436` | `nW` | `logs/T25_ngspice_crit.log` |
| `p_stat_1` (tĩnh `ADD 1111+0001`) | `111.249` | `nW` | `logs/T25_ngspice_crit.log` |
| **`p_stat_avg`** (công suất tĩnh trung bình) | **`95.3962`** | `nW` | `logs/T25_ngspice_crit.log` |
| **`p_avg_crit`** (công suất TB đường găng) | **`19.3451`** | `µW` | `logs/T25_ngspice_crit.log` |
| `e_rise` / `e_fall` / **`e_sw_avg`** | `343.562` / `426.355` / **`384.959`** | `fJ` | `logs/T25_ngspice_crit.log` |
| `p_peak_crit` | `933.113` | `µW` | `logs/T25_ngspice_crit.log` |
| **`pdp_crit`** (`p_avg_crit × tpd_r3`) | **`15.9131`** | `fJ` | `logs/T25_ngspice_crit.log` |
| **`p_avg_reg`** (TB toàn chu kỳ `0–480 ns`) | **`26.1112`** | `µW` | `logs/T25_ngspice_reg.log` |
| **`e_total_reg`** / `e_per_vec` | **`12.5208`** `pJ` / `521.700` `fJ` | `pJ` / `fJ` | `logs/T25_ngspice_reg.log` |
| `p_peak_reg` | `4.42845` | `mW` | `logs/T25_ngspice_reg.log` |
| **`pdp_reg`** (`p_avg_reg × tpd_r3`) | **`21.4788`** | `fJ` | `logs/T25_ngspice_reg.log` |

### 5.2. Năng lượng & công suất trung bình từng phép toán trong `T25` (`60 ns`/phép)
| Phép toán | Năng lượng `E_op` (`pJ`) | Công suất TB `P_op` (`µW`) | Tỉ lệ % trên `e_total_reg` |
|---|---:|---:|---:|
| `ADD` | `0.62291` | `10.3819` | `4.98%` |
| `SUB` | `2.30121` | `38.3535` | `18.38%` |
| `AND` | `1.51417` | `25.2362` | `12.09%` |
| `OR` | `2.16655` | `36.1092` | `17.30%` |
| `XOR` | `1.76363` | `29.3938` | `14.09%` |
| `NOT` | `1.36677` | `22.7794` | `10.92%` |
| `SHL` | `1.24359` | `20.7265` | `9.93%` |
| `SHR` | `1.54345` | `25.7242` | `12.33%` |
| **Tổng 8 phép** | **`12.5223`** | — | **`100.01%`** |

## 6. Trích xuất PEX (T50) & Ma trận đối chiếu Pre vs Post × `ff/tt/ss` (T51–T53)
- **Thành phần ký sinh RCX/PEX (`sim/post_layout/top_alu4_pex.spice`, `logs/T50_pex.log`):** `1174` tụ ký sinh `C*` (tổng **`879.633410` fF**, min `0.102150` fF, max `232.270000` fF) và `2594` điện trở ký sinh `R*` (min `0.002189` Ω, max `89602.90` Ω, avg `532.061878` Ω).

### 6.1. Ma trận tổng hợp 6 trường hợp (`reports/t53_comparison_metrics.csv`)
| Trường hợp | Luồng | Góc | `tpd_r3` (`ps`) | `tpd_cout` (`ps`) | `tr_r3` / `tf_r3` (`ps`) | `fmax_comb` (`MHz`) | `p_stat_avg` (`nW`) | `p_avg_crit` (`µW`) | `e_sw_avg` (`fJ`) | `p_peak_crit` (`µW`) | `pdp_crit` (`fJ`) |
|---|---|---|---:|---:|---|---:|---:|---:|---:|---:|---:|
| `Pre_ff` | Pre-Layout | `ff` | `586.12` | `483.31` | `113.07` / `81.27` | `1706.14` | `2390.25` | `21.52` | `395.13` | `1202.73` | **`12.62`** |
| `Pre_tt` | Pre-Layout | `tt` | `822.59` | `668.05` | `144.91` / `101.39` | `1215.67` | `95.40` | `19.35` | `384.96` | `933.11` | **`15.91`** |
| `Pre_ss` | Pre-Layout | `ss` | `1260.34` | `1008.32` | `203.27` / `136.57` | `793.44` | `13.09` | `19.48` | `388.92` | `649.61` | **`24.55`** |
| `Post_ff` | Post-Layout PEX | `ff` | `1263.54` | `1003.35` | `164.24` / `109.92` | `791.43` | `2387.77` | `37.65` | `717.88` | `964.82` | **`47.58`** |
| `Post_tt` | Post-Layout PEX | `tt` | `1755.04` | `1370.93` | `204.47` / `135.09` | `569.79` | `92.49` | `35.21` | `702.39` | `734.63` | **`61.80`** |
| `Post_ss` | Post-Layout PEX | `ss` | `2663.67` | `2045.23` | `277.54` / `179.90` | `375.42` | `9.88` | `35.35` | `706.20` | `539.82` | **`94.15`** |

### 6.2. Phân rã 4 chặng đường găng `B0 → Result3` và nhánh `c3 → Cout`
| Trường hợp | `B0 → c1` (`ps` / `%`) | `c1 → c2` (`ps` / `%`) | `c2 → c3` (`ps` / `%`) | `c3 → Result3` (`ps` / `%`) | `tphl_r3` (`ps`) | `c3 → Cout` (`ps`) |
|---|---|---|---|---|---:|---:|
| `Pre_ff` | `153.44` (`26.4%`) | `83.12` (`14.3%`) | `83.67` (`14.4%`) | `261.81` (`45.0%`) | `582.04` | `160.73` |
| `Pre_tt` | `210.12` (`25.8%`) | `115.64` (`14.2%`) | `116.45` (`14.3%`) | `370.95` (`45.6%`) | `813.16` | `223.02` |
| `Pre_ss` | `313.10` (`25.2%`) | `177.30` (`14.3%`) | `178.02` (`14.3%`) | `574.72` (`46.2%`) | `1243.14` | `339.52` |
| `Post_ff` | `355.87` (`28.6%`) | `180.13` (`14.5%`) | `181.66` (`14.6%`) | `524.71` (`42.2%`) | `1242.38` | `267.07` |
| `Post_tt` | `478.00` (`27.8%`) | `246.45` (`14.4%`) | `248.99` (`14.5%`) | `743.32` (`43.3%`) | `1716.76` | `370.58` |
| `Post_ss` | `701.25` (`27.0%`) | `368.91` (`14.2%`) | `373.52` (`14.4%`) | `1153.35` (`44.4%`) | `2597.04` | `560.19` |

- **Hệ số tác động RCX tại góc `tt` (`Post_tt / Pre_tt`):** `tpd_r3` tăng **`2.134×`** (`822.59 → 1755.04 ps`), `tpd_cout` tăng **`2.052×`**, `e_sw_avg` tăng **`1.825×`**, `p_peak_crit` giảm xuống **`0.787×`**, `pdp_crit` tăng **`3.884×`**.

## 7. Phần kiểm chứng ngược RTL & So sánh tham khảo Yosys (tích hợp từ `rtl/results/t73_rtl_report_data.md`)

### 1. Tuyên bố phương pháp luận (Bắt buộc)
- **Vai trò kiểm chứng ngược của RTL:** Mô hình Verilog hành vi `rtl/src/alu4_rtl.v` (`75` dòng, ánh xạ 1:1 cổng logic `A[3:0]`, `B[3:0]`, `S[2:0]`, `Result[3:0]`, `Cout` theo `.subckt top_alu4` trong `verification/lvs/top_alu4_sch.spice`) được xây dựng **sau khi hoàn tất thiết kế & xác minh vật lý full-custom `top_alu4` (Pha P0–P5)** nhằm làm chuẩn tham chiếu hành vi ngược (*reverse behavioral reference verification*), **không phải** điểm xuất phát của luồng thiết kế đồ án.
- **Tính chất tham khảo của kết quả tổng hợp Yosys (T72):** Netlist chuẩn cell `rtl/synth/alu4_synth_sky130.v` (`sky130_fd_sc_hd`, góc `tt`, `25 °C`, `1.80 V`) chỉ dùng để **so sánh tham khảo (benchmark)** về độ phức tạp logic/số MOSFET với mạch full-custom `top_alu4` (`488` MOSFET, `5350.350` µm² chip / `4684.400` µm² core đã qua DRC=0, LVS match 5 cấp, RCX PEX `tt/ss/ff`), tuyệt đối **không thay thế** kết quả thiết kế full-custom.

### 2. Môi trường công cụ RTL thực tế trong container (`./scripts/run_eda.sh`)
| Thành phần | Phiên bản / Đường dẫn đo trực tiếp | Vai trò | File bằng chứng |
|---|---|---|---|
| Trình biên dịch Verilog | `Icarus Verilog version 14.0 (devel) (s20251012-145-g9b0d46b4-dirty)` | Biên dịch RTL & Gate-Level (`-Wall`) | `logs/T70_rtl_exhaustive.log`, `logs/T72_yosys_gls.log` |
| Runtime mô phỏng | `Icarus Verilog runtime version 14.0 (devel) (s20251012-145-g9b0d46b4-dirty)` | Thực thi mô phỏng 2048 vector & 24 vector | `logs/T70_rtl_exhaustive.log`, `logs/T71_rtl_vs_ngspice.log` |
| Bộ kiểm tra tĩnh (có sẵn) | `Verilator 5.046 2026-02-28 rev v5.046` | Công cụ kiểm chứng có sẵn trong container 2026.04 | `logs/T70_rtl_exhaustive.log` |
| Công cụ tổng hợp logic | `Yosys 0.64 (git sha1 6d2c445ae, g++ 13.3.0-6ubuntu2~24.04.1 -fPIC -O3)` | Tổng hợp tham khảo `alu4_rtl` sang `sky130_fd_sc_hd` | `logs/T72_yosys_gls.log` |
| Thư viện Liberty (`tt`) | `/foss/pdks/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib` | Góc `tt`, `25 °C`, `1.80 V` dùng cho `abc -liberty` & `stat -liberty` | `logs/T72_yosys_gls.log` |
| Mô hình Verilog & Netlist PDK | `/foss/pdks/sky130A/libs.ref/sky130_fd_sc_hd/verilog/primitives.v`, `/foss/pdks/sky130A/libs.ref/sky130_fd_sc_hd/verilog/sky130_fd_sc_hd.v`, `/foss/pdks/sky130A/libs.ref/sky130_fd_sc_hd/spice/sky130_fd_sc_hd.spice`, `/foss/pdks/sky130A/libs.ref/sky130_fd_sc_hd/cdl/sky130_fd_sc_hd.cdl` | Mô phỏng GLS (`-DFUNCTIONAL -DUNIT_DELAY=#1`) & đếm MOSFET từng standard cell | `logs/T72_yosys_gls.log` |

### 3. T70 — Kiểm chứng vét cạn 2048 tổ hợp mô hình RTL
- **Kết quả vét cạn:** Khớp **2048 / 2048** (`100.00%`, `10240/10240` bit) giữa `rtl/results/t70_rtl_exhaustive.csv` và mô hình vàng Python độc lập `scripts/verify_t23_regression.py::golden_model_alu4` (`IVERILOG_EXIT=0`, `VVP_EXIT=0`, `VERIFY_PY_EXIT=0`).
- **Trường hợp biên:** **`13/13` PASS** (`ADD 0+0`, `15+1`, `15+15`; `SUB 0-0`, `0-1`, `5-5`, `15-0`; `NOT 10` với `B=0` và `B=15`; `SHL 8/15`; `SHR 1/15`).

#### 3.1. Thống kê 8 phép toán (`t70_summary.md`)
| S[2:0] | Phép toán | Khớp / Tổng | Số vector `Cout=1` |
|---|---|---|---|
| `000` | `ADD` | `256/256` | `120` |
| `001` | `SUB` | `256/256` | `136` |
| `010` | `AND` | `256/256` | `0` |
| `011` | `OR` | `256/256` | `0` |
| `100` | `XOR` | `256/256` | `0` |
| `101` | `NOT` | `256/256` | `0` |
| `110` | `SHL` | `256/256` | `0` |
| `111` | `SHR` | `256/256` | `0` |

#### 3.2. Kiểm tra 13 trường hợp biên (`t70_summary.md`)
| Trường hợp biên | S | A | B | RTL (`Cout`, `Result`) | Golden (`Cout`, `Result`) | Kết quả |
|---|---|---|---|---|---|---|
| ADD 0+0 | `000` (`ADD`) | `0000` (`0`) | `0000` (`0`) | `C=0`, `R=0000` (`0`) | `C=0`, `R=0000` (`0`) | **PASS** |
| ADD 15+1 | `000` (`ADD`) | `1111` (`15`) | `0001` (`1`) | `C=1`, `R=0000` (`0`) | `C=1`, `R=0000` (`0`) | **PASS** |
| ADD 15+15 | `000` (`ADD`) | `1111` (`15`) | `1111` (`15`) | `C=1`, `R=1110` (`14`) | `C=1`, `R=1110` (`14`) | **PASS** |
| SUB 0-0 | `001` (`SUB`) | `0000` (`0`) | `0000` (`0`) | `C=1`, `R=0000` (`0`) | `C=1`, `R=0000` (`0`) | **PASS** |
| SUB 0-1 | `001` (`SUB`) | `0000` (`0`) | `0001` (`1`) | `C=0`, `R=1111` (`15`) | `C=0`, `R=1111` (`15`) | **PASS** |
| SUB 5-5 | `001` (`SUB`) | `0101` (`5`) | `0101` (`5`) | `C=1`, `R=0000` (`0`) | `C=1`, `R=0000` (`0`) | **PASS** |
| SUB 15-0 | `001` (`SUB`) | `1111` (`15`) | `0000` (`0`) | `C=1`, `R=1111` (`15`) | `C=1`, `R=1111` (`15`) | **PASS** |
| NOT 10 (B=0) | `101` (`NOT`) | `1010` (`10`) | `0000` (`0`) | `C=0`, `R=0101` (`5`) | `C=0`, `R=0101` (`5`) | **PASS** |
| NOT 10 (B=15) | `101` (`NOT`) | `1010` (`10`) | `1111` (`15`) | `C=0`, `R=0101` (`5`) | `C=0`, `R=0101` (`5`) | **PASS** |
| SHL 8 | `110` (`SHL`) | `1000` (`8`) | `1111` (`15`) | `C=0`, `R=0000` (`0`) | `C=0`, `R=0000` (`0`) | **PASS** |
| SHL 15 | `110` (`SHL`) | `1111` (`15`) | `1111` (`15`) | `C=0`, `R=1110` (`14`) | `C=0`, `R=1110` (`14`) | **PASS** |
| SHR 1 | `111` (`SHR`) | `0001` (`1`) | `1111` (`15`) | `C=0`, `R=0000` (`0`) | `C=0`, `R=0000` (`0`) | **PASS** |
| SHR 15 | `111` (`SHR`) | `1111` (`15`) | `1111` (`15`) | `C=0`, `R=0111` (`7`) | `C=0`, `R=0111` (`7`) | **PASS** |

### 4. T71 — Đối chiếu 3 chiều: RTL ↔ Pre-Layout Ngspice (T23) ↔ Post-Layout PEX (T51)
- **RTL (`alu4_rtl.v`) vs Pre-Layout Ngspice (`logs/T23_ngspice.log`):** **120 / 120 bit (`24 / 24` vector = 100.00%)** (ngưỡng chuyển đổi logic `0.9 V`).
- **RTL (`alu4_rtl.v`) vs Post-Layout PEX (`logs/T51_pex_regression.log`):** **120 / 120 bit (`24 / 24` vector = 100.00%)** (`IVERILOG_EXIT=0`, `VVP_EXIT=0`, `SCRIPT_EXIT=0`).

| Vec | Phép | S | A | B | RTL (`C, R`) | Pre-Ngspice T23 (`C, R`) | Điện áp T23 `Cout, R3..R0` (V) | PEX-Ngspice T51 (`C, R`) | Điện áp T51 `Cout, R3..R0` (V) | Khớp |
|---|---|---|---|---|---|---|---|---|---|---|
| V00 | ADD | `000` | `0000` | `0000` | `C=0 R=0000` | `C=0 R=0000` | `1.216e-06`, `1.216e-06`, `1.216e-06`, `1.216e-06`, `1.216e-06` | `C=0 R=0000` | `1.400e-06`, `1.400e-06`, `1.400e-06`, `1.400e-06`, `1.400e-06` | **PASS** |
| V01 | ADD | `000` | `0101` | `0011` | `C=0 R=1000` | `C=0 R=1000` | `1.220e-06`, `1.800e+00`, `1.443e-07`, `1.207e-06`, `3.722e-07` | `C=0 R=1000` | `1.400e-06`, `1.800e+00`, `1.878e-06`, `1.401e-06`, `1.592e-06` | **PASS** |
| V02 | ADD | `000` | `1111` | `0001` | `C=1 R=0000` | `C=1 R=0000` | `1.800e+00`, `1.573e-06`, `1.218e-06`, `1.218e-06`, `1.218e-06` | `C=1 R=0000` | `1.800e+00`, `1.609e-06`, `1.401e-06`, `1.401e-06`, `1.400e-06` | **PASS** |
| V03 | SUB | `001` | `0111` | `0010` | `C=1 R=0101` | `C=1 R=0101` | `1.800e+00`, `6.396e-07`, `1.800e+00`, `1.218e-06`, `1.800e+00` | `C=1 R=0101` | `1.800e+00`, `1.401e-06`, `1.800e+00`, `1.402e-06`, `1.800e+00` | **PASS** |
| V04 | SUB | `001` | `1010` | `1010` | `C=1 R=0000` | `C=1 R=0000` | `1.800e+00`, `1.573e-06`, `1.997e-06`, `3.578e-06`, `1.582e-06` | `C=1 R=0000` | `1.800e+00`, `1.427e-06`, `1.699e-06`, `1.401e-06`, `1.656e-06` | **PASS** |
| V05 | SUB | `001` | `0000` | `0001` | `C=0 R=1111` | `C=0 R=1111` | `1.071e-06`, `1.800e+00`, `1.800e+00`, `1.800e+00`, `1.800e+00` | `C=0 R=1111` | `1.398e-06`, `1.800e+00`, `1.800e+00`, `1.800e+00`, `1.800e+00` | **PASS** |
| V06 | AND | `010` | `1010` | `1100` | `C=0 R=1000` | `C=0 R=1000` | `1.589e-06`, `1.800e+00`, `1.891e-06`, `1.804e-06`, `2.797e-06` | `C=0 R=1000` | `1.344e-06`, `1.800e+00`, `1.070e-06`, `1.602e-06`, `1.708e-06` | **PASS** |
| V07 | AND | `010` | `1111` | `1111` | `C=0 R=1111` | `C=0 R=1111` | `1.216e-06`, `1.800e+00`, `1.800e+00`, `1.800e+00`, `1.800e+00` | `C=0 R=1111` | `1.401e-06`, `1.800e+00`, `1.800e+00`, `1.800e+00`, `1.800e+00` | **PASS** |
| V08 | AND | `010` | `1111` | `0000` | `C=0 R=0000` | `C=0 R=0000` | `1.216e-06`, `1.218e-06`, `1.218e-06`, `1.218e-06`, `1.218e-06` | `C=0 R=0000` | `1.430e-06`, `1.663e-06`, `1.661e-06`, `1.661e-06`, `1.596e-06` | **PASS** |
| V09 | OR | `011` | `1010` | `0101` | `C=0 R=1111` | `C=0 R=1111` | `1.217e-06`, `1.800e+00`, `1.800e+00`, `1.800e+00`, `1.800e+00` | `C=0 R=1111` | `1.372e-06`, `1.800e+00`, `1.800e+00`, `1.800e+00`, `1.800e+00` | **PASS** |
| V10 | OR | `011` | `0000` | `0000` | `C=0 R=0000` | `C=0 R=0000` | `1.425e-06`, `2.680e-06`, `5.950e-07`, `2.688e-06`, `5.921e-07` | `C=0 R=0000` | `1.400e-06`, `1.401e-06`, `1.401e-06`, `1.401e-06`, `1.401e-06` | **PASS** |
| V11 | OR | `011` | `1111` | `1111` | `C=0 R=1111` | `C=0 R=1111` | `1.155e-06`, `1.800e+00`, `1.800e+00`, `1.800e+00`, `1.800e+00` | `C=0 R=1111` | `1.484e-06`, `1.800e+00`, `1.800e+00`, `1.800e+00`, `1.800e+00` | **PASS** |
| V12 | XOR | `100` | `1010` | `1100` | `C=0 R=0110` | `C=0 R=0110` | `1.275e-06`, `1.963e-06`, `1.800e+00`, `1.800e+00`, `1.930e-06` | `C=0 R=0110` | `1.419e-06`, `1.406e-06`, `1.800e+00`, `1.800e+00`, `1.641e-06` | **PASS** |
| V13 | XOR | `100` | `1111` | `1111` | `C=0 R=0000` | `C=0 R=0000` | `1.215e-06`, `1.217e-06`, `6.778e-07`, `3.655e-07`, `1.213e-06` | `C=0 R=0000` | `1.400e-06`, `1.400e-06`, `1.401e-06`, `1.401e-06`, `1.400e-06` | **PASS** |
| V14 | XOR | `100` | `1010` | `0101` | `C=0 R=1111` | `C=0 R=1111` | `1.216e-06`, `1.800e+00`, `1.800e+00`, `1.800e+00`, `1.800e+00` | `C=0 R=1111` | `1.401e-06`, `1.800e+00`, `1.800e+00`, `1.800e+00`, `1.800e+00` | **PASS** |
| V15 | NOT | `101` | `1010` | `0000` | `C=0 R=0101` | `C=0 R=0101` | `1.106e-06`, `1.407e-06`, `1.800e+00`, `1.405e-06`, `1.800e+00` | `C=0 R=0101` | `1.472e-06`, `1.698e-06`, `1.800e+00`, `1.703e-06`, `1.800e+00` | **PASS** |
| V16 | NOT | `101` | `1010` | `1111` | `C=0 R=0101` | `C=0 R=0101` | `1.208e-06`, `1.216e-06`, `1.800e+00`, `1.216e-06`, `1.800e+00` | `C=0 R=0101` | `1.414e-06`, `1.400e-06`, `1.800e+00`, `1.400e-06`, `1.800e+00` | **PASS** |
| V17 | NOT | `101` | `0000` | `1010` | `C=0 R=1111` | `C=0 R=1111` | `1.216e-06`, `1.800e+00`, `1.800e+00`, `1.800e+00`, `1.800e+00` | `C=0 R=1111` | `1.400e-06`, `1.800e+00`, `1.800e+00`, `1.800e+00`, `1.800e+00` | **PASS** |
| V18 | SHL | `110` | `0101` | `0000` | `C=0 R=1010` | `C=0 R=1010` | `1.214e-06`, `1.800e+00`, `2.835e-07`, `1.800e+00`, `2.822e-07` | `C=0 R=1010` | `1.399e-06`, `1.800e+00`, `1.272e-06`, `1.800e+00`, `1.047e-06` | **PASS** |
| V19 | SHL | `110` | `1000` | `1111` | `C=0 R=0000` | `C=0 R=0000` | `1.015e-06`, `1.041e-06`, `1.226e-06`, `1.042e-06`, `1.227e-06` | `C=0 R=0000` | `1.429e-06`, `1.611e-06`, `1.400e-06`, `1.509e-06`, `1.401e-06` | **PASS** |
| V20 | SHL | `110` | `1111` | `1111` | `C=0 R=1110` | `C=0 R=1110` | `1.216e-06`, `1.800e+00`, `1.800e+00`, `1.800e+00`, `1.221e-06` | `C=0 R=1110` | `1.400e-06`, `1.800e+00`, `1.800e+00`, `1.800e+00`, `1.400e-06` | **PASS** |
| V21 | SHR | `111` | `1010` | `0000` | `C=0 R=0101` | `C=0 R=0101` | `1.220e-06`, `1.963e-06`, `1.800e+00`, `1.005e-06`, `1.800e+00` | `C=0 R=0101` | `1.400e-06`, `1.985e-06`, `1.800e+00`, `1.975e-06`, `1.800e+00` | **PASS** |
| V22 | SHR | `111` | `0001` | `1111` | `C=0 R=0000` | `C=0 R=0000` | `1.216e-06`, `1.225e-06`, `1.128e-06`, `1.224e-06`, `1.124e-06` | `C=0 R=0000` | `1.543e-06`, `1.400e-06`, `1.544e-06`, `1.400e-06`, `1.817e-06` | **PASS** |
| V23 | SHR | `111` | `1111` | `1111` | `C=0 R=0111` | `C=0 R=0111` | `1.239e-06`, `1.220e-06`, `1.800e+00`, `1.800e+00`, `1.800e+00` | `C=0 R=0111` | `1.495e-06`, `1.401e-06`, `1.800e+00`, `1.800e+00`, `1.800e+00` | **PASS** |

### 5. T72 — Tổng hợp tham khảo Yosys + `sky130_fd_sc_hd`, GLS 2048 vector & đối chiếu Full-Custom
- **Tổng hợp Yosys 0.64 (`rtl/synth/synth_alu4.ys`):** `YOSYS_EXIT=0`; netlist `rtl/synth/alu4_synth_sky130.v` (`7534` bytes) gồm **`66` standard cells** thuộc **`26` loại** (`0` cell chưa map); tổng diện tích cell pre-P&R theo `.lib` = **`401.635200` µm²** (Yosys `stat -liberty`: `401.6352` µm²).
- **Mô phỏng Gate-Level vét cạn (`GLS`):** `GLS_IVERILOG_EXIT=0`, `GLS_VVP_EXIT=0`, `VERIFY_GLS_EXIT=0`; `GLS vs RTL = 2048/2048 (10240/10240 bits = 100.00%)`; `GLS vs Golden = 2048/2048 (10240/10240 bits = 100.00%)`.
- **Đếm MOSFET trực tiếp từ PDK `.spice` & `.cdl`:** **`460` MOSFET** (`229N + 231P`, khớp `26/26` loại cell giữa `.spice` và `.cdl`), đối chiếu tham khảo với **`488` MOSFET** (`244N + 244P`) của thiết kế full-custom `top_alu4` *(chi tiết 26 loại cell xem `rtl/results/t72_synth_vs_custom.md` §3)*.

#### 5.1. Bảng so sánh tham khảo Yosys Standard-Cell vs Full-Custom `top_alu4`
| Tiêu chí | Yosys + `sky130_fd_sc_hd` (Tham khảo, pre-P&R) | Full-Custom `top_alu4` (Thiết kế chính thức T38/T41) | Chênh lệch / Ghi chú nguồn |
|---|---|---|---|
| Phương pháp thiết kế | Tổng hợp logic tự động từ `rtl/src/alu4_rtl.v` (Yosys 0.64 + ABC) | Thủ công từ mức transistor → cell → slice → top (Xschem/Magic/Netgen) | RTL là mô hình kiểm chứng ngược (`T70`) |
| Số cell tiêu chuẩn / khối | `66` standard cells (`26` loại) | `10` subcell top (`4× slice_alu1b`, `4× inv`, `1× nor2`, `1× nand2`; phẳng `64` cell cơ bản) | Nguồn: `alu4_synth_sky130.v` vs `top_alu4_lvs.rpt` |
| Tổng số MOSFET | **`460` MOSFET** (`229N + 231P`) | **`488` MOSFET** (`244N + 244P`) | Bản Yosys ít hơn `5.7%` về số lượng (`460` vs `488`); nguồn: `.spice`/`.cdl` PDK vs `top_alu4_lay.spice` |
| Diện tích (µm²) | **`401.635` µm²** *(chỉ tổng `area` của 66 cell trong `.lib`, **chưa gồm** dây nối, tap/welltap, decap, filler, vòng nguồn & hệ số chiếm chỗ P&R)* | **`5350.350` µm²** tổng chip (`53.000 × 100.950` µm); vùng lõi **`4684.400` µm²** (`49.000 × 95.600` µm) *(layout thực tế đã P&R, 4 lớp kim loại)* | **Không so trực tiếp 1:1** giữa pre-P&R cell area và post-P&R GDSII area; nguồn: `stat -liberty` vs `RR_T38.md` |
| Mức xác minh vật lý | Chỉ xác minh logic Gate-Level 0-delay/unit-delay (`GLS`) | Đã qua **DRC = 0** (Magic `drc(full)`), **LVS match uniquely** (5 cấp), **RCX PEX + góc `tt/ss/ff`** (`T40–T53`) | Chỉ bản full-custom có dữ liệu layout & ký sinh thật |

#### Ghi chú kỹ thuật về so sánh tham khảo
1. **Vì sao số transistor bản Yosys ít hơn (`460` vs `488`):** Kiến trúc full-custom dùng topology cố định theo `slice_alu1b` (dùng 6× `cell_mux2` transmission-gate và 1× `cell_fa` 44T trên mỗi bit) tối ưu tính mô-đun đều đặn và tự động hóa phân cấp; trong khi Yosys/ABC tối ưu trực tiếp bảng chân trị phẳng của 8 opcode thành các cổng phức hợp (AOI/OAI, `maj3`, `xnor2`) nên rút gọn số transistor logic tổ hợp.
2. **Lưu ý về các cell `lpflow_*`:** Script tổng hợp dùng thẳng `read_liberty -lib` theo quy chuẩn lệnh chuẩn không khai báo danh sách `dont_use`, do đó ABC đã chọn 1× `sky130_fd_sc_hd__lpflow_inputiso1p_1` và 4× `sky130_fd_sc_hd__lpflow_isobufsrc_1` để tối ưu hàm mục tiêu. Với luồng ASIC băng tape-out thực thụ (OpenLane/LibreLane), các cell cô lập nguồn `lpflow_*` thường bị đưa vào `dont_use` nếu không thiết kế miền nguồn rời.
3. **Vì sao diện tích không so thẳng:** `401.635 µm²` là tổng diện tích hình học của riêng 66 standard cell trước Place & Route (density thực tế thường chỉ đạt 40–60%, chưa kể welltap/decap/filler và hành lang định tuyến), còn `5350.350 µm²` (`4684.400 µm²` core) của `top_alu4` là toàn bộ diện tích chip hoàn chỉnh sau định tuyến `metal1..metal4`, lưới `VDD`/`GND` và 18 pin ngoại vi.

### 6. Danh mục tài liệu tham chiếu phần RTL
1. **Container & bộ công cụ EDA nguồn mở (`IIC-OSIC-TOOLS` 2026.04):** [hpretl/iic-osic-tools](https://github.com/iic-jku/iic-osic-tools) (cài đặt sẵn `Icarus Verilog 14.0`, `Verilator 5.046`, `Yosys 0.64`, PDK `sky130A`).
2. **Icarus Verilog (`iverilog`, `vvp`):** [iverilog(1) — Ubuntu Manpages](https://manpages.ubuntu.com/manpages/tenacious/man1/iverilog.1.html).
3. **Luồng tổng hợp logic Yosys + Technology Mapping với thư viện `.lib`:** [Yosys Open SYnthesis Suite](https://yosyshq.net/yosys/), [Technology Mapping — ChipVerify](https://chipverify.com/rtl-synthesis/technology-mapping), [Yosys Logic Synthesis](https://blinknbuild.in/courses/asic-vlsi-flow/vol02-yosys-synthesis.html).
4. **Thư viện chuẩn cell SkyWater SKY130 HD (`sky130_fd_sc_hd`):** [SkyWater SKY130 PDK](https://skywater-pdk.readthedocs.io/en/main/) và các file gốc trong container (`/foss/pdks/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib`, `/foss/pdks/sky130A/libs.ref/sky130_fd_sc_hd/verilog/sky130_fd_sc_hd.v`, `/foss/pdks/sky130A/libs.ref/sky130_fd_sc_hd/spice/sky130_fd_sc_hd.spice`, `/foss/pdks/sky130A/libs.ref/sky130_fd_sc_hd/cdl/sky130_fd_sc_hd.cdl`).

## 8. Danh mục 13 hình ảnh báo cáo đã kiểm tra (`> 0 B`, PNG IHDR hợp lệ)
| STT | Mã hình | Đường dẫn file | Dung lượng (bytes) | Độ phân giải (px) | Mô tả |
|---|---|---|---:|---:|---|
| 1 | `cell_inv_layout` | `reports/t903/cell_inv_layout.png` | `314850` | `2158 × 1781` | Layout cell_inv (2T, 4 ports) |
| 2 | `cell_nand2_layout` | `reports/t903/cell_nand2_layout.png` | `386970` | `2792 × 1781` | Layout cell_nand2 (4T, 5 ports) |
| 3 | `cell_nor2_layout` | `reports/t903/cell_nor2_layout.png` | `384044` | `2792 × 1781` | Layout cell_nor2 (4T, 5 ports) |
| 4 | `cell_xor2_layout` | `reports/t903/cell_xor2_layout.png` | `442898` | `3504 × 1762` | Layout cell_xor2 (4× cell_nand2 = 16T, 5 ports) |
| 5 | `cell_mux2_layout` | `reports/t903/cell_mux2_layout.png` | `469998` | `3187 × 1869` | Layout cell_mux2 (4T TG, 7 ports) |
| 6 | `cell_fa_layout` | `reports/t903/cell_fa_layout.png` | `514410` | `5180 × 1440` | Layout cell_fa (2× xor2 + 3× nand2 = 44T, 7 ports) |
| 7 | `slice_alu1b_layout` | `reports/t903/slice_alu1b_layout.png` | `698906` | `4027 × 2023` | Layout slice_alu1b (16 subcells = 118T, 15 ports) |
| 8 | `top_alu4_layout` | `reports/t38_top_alu4_layout.png` | `1476815` | `2810 × 4146` | Layout toàn chip top_alu4 (10 subcells = 488T, 18 ports) |
| 9 | `pre_critical_path_wave` | `reports/t24_critical_path_waveform.png` | `511816` | `2800 × 2200` | Dạng sóng đường găng & chuỗi carry Pre-Layout (T24) |
| 10 | `pre_power_waveform` | `reports/t25_power_waveform.png` | `428384` | `3000 × 2000` | Dạng sóng công suất tức thời đường găng Pre-Layout (T25) |
| 11 | `pex_critical_path_wave` | `reports/t51_pex_critical_path_waveform.png` | `447263` | `2787 × 1870` | So sánh dạng sóng Pre-Layout vs Post-Layout PEX (T51) |
| 12 | `corners_delay_pdp` | `reports/t53_delay_pdp_corners.png` | `334743` | `2952 × 1994` | Biểu đồ so sánh trễ, công suất tĩnh, E_sw & PDP Pre/Post × ff/tt/ss (T53) |
| 13 | `carry_stage_breakdown` | `reports/t53_carry_stage_breakdown.png` | `322401` | `3042 × 1356` | Biểu đồ phân rã 4 chặng đường găng carry Pre/Post × ff/tt/ss (T53) |

## 9. Danh mục tài liệu tham chiếu chính thức
1. **IIC-OSIC-TOOLS (Container & EDA Flow 2026.04):** [https://github.com/iic-jku/iic-osic-tools](https://github.com/iic-jku/iic-osic-tools)
2. **SkyWater SKY130 PDK — Design Rules & Device Details (`sky130A`):** [Periphery Rules](https://skywater-pdk.readthedocs.io/en/main/rules/periphery.html), [Device Details](https://skywater-pdk.readthedocs.io/en/main/rules/device-details.html), [SKY130 PDK Docs](https://skywater-pdk.readthedocs.io/en/main/)
3. **Magic VLSI Layout Tool & RCX PEX:** [Magic User Guide](https://opencircuitdesign.com/magic/userguide.html), [Magic How-To](https://opencircuitdesign.com/magic/howto.html), [ext Command Reference](https://opencircuitdesign.com/magic/commandref/ext.html), [ext2spice Command Reference](https://opencircuitdesign.com/magic/commandref/ext2spice.html)
4. **Netgen LVS:** [Netgen Reference](https://opencircuitdesign.com/netgen/reference.html)
5. **Ngspice 46:** [Ngspice 46 User's Manual](https://ngspice.sourceforge.io/docs/ngspice-46-manual.pdf)
6. **Icarus Verilog (`iverilog` / `vvp`):** [iverilog(1) — Ubuntu Manpages](https://manpages.ubuntu.com/manpages/tenacious/man1/iverilog.1.html)
7. **Yosys & Standard-Cell Technology Mapping:** [Yosys Open SYnthesis Suite](https://yosyshq.net/yosys/), [Technology Mapping — ChipVerify](https://chipverify.com/rtl-synthesis/technology-mapping), [Yosys Logic Synthesis](https://blinknbuild.in/courses/asic-vlsi-flow/vol02-yosys-synthesis.html)
