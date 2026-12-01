# BÁO CÁO KỸ THUẬT CUỐI KỲ: THIẾT KẾ VÀ PHÂN TÍCH MẠCH ALU 4-BIT FULL-CUSTOM TRÊN CÔNG NGHỆ SKYWATER SKY130A

- **Tên đề tài:** Design and Analysis of 4-bit ALU (Full-Custom IC Design)
- **Công nghệ PDK:** SkyWater Open-Source `sky130A` (130 nm CMOS, `nfet_01v8` / `pfet_01v8`, $V_{DD} = 1.8\ \text{V}$)
- **Tài liệu nguồn chuẩn hóa:** [`t60_report_data.md`](t60_report_data.md) (đóng gói tự động từ toàn bộ bằng chứng đo thật T00–T53, T903 và T70–T73)
- **Ngày hoàn thiện báo cáo:** 2026-12-01

---

## Chương 1 — Tổng quan, Đặc tả & Kiến trúc hệ thống

### 1.1. Mục tiêu đồ án
Đồ án thực hiện trọn vẹn quy trình thiết kế vi mạch tương tự/số bán dẫn **Full-Custom ở mức transistor** cho khối **ALU 4-bit (Arithmetic Logic Unit)** thực thi đầy đủ **8 phép toán số học và logic** trên hai toán hạng 4-bit `A[3:0]`, `B[3:0]`, mã chọn 3-bit `S[2:0]`, tạo ngõ ra `Result[3:0]` và cờ nhớ/mượn `Cout`. Toàn bộ luồng công việc tuân thủ trình tự công nghiệp khép kín:

$$\text{Đặc tả (Spec)} \rightarrow \text{Schematic \& Mô phỏng Pre-Layout} \rightarrow \text{Layout phân cấp} \rightarrow \text{DRC/LVS Sign-off} \rightarrow \text{PEX RCX \& Góc quy trình } (ff/tt/ss) \rightarrow \text{Kiểm chứng ngược RTL}$$

### 1.2. Bảng đặc tả 8 phép toán (`DECISIONS.md`)
Mạch tổ hợp thuần túy (không clock), kích thước nguồn/tải chuẩn hóa ở mức $V_{DD} = 1.8\ \text{V}$, tụ tải ngõ ra $C_L = 10\ \text{fF}$ trên cả 5 chân `Result[3:0]` và `Cout`, thời gian chuyển sườn xung vào $t_r = t_f = 100\ \text{ps}$, ngưỡng chuyển đổi logic và đo trễ truyền lan tại $50\%\ V_{DD} = 0.9\ \text{V}$.

| Mã chọn `S2 S1 S0` | Phép toán | Biểu thức chức năng | Quy ước cờ `Cout` | Nguồn đặc tả |
|---|---|---|---|---|
| `000` | `ADD` | `A + B` | Carry-out của `A + B` | `DECISIONS.md` |
| `001` | `SUB` | `A + ~B + 1` | Carry-out của `A + ~B + 1` (`1` nếu `A ≥ B`, không mượn) | `DECISIONS.md` |
| `010` | `AND` | `A · B` | `0` (bị gate về `0` ở tầng top) | `DECISIONS.md` |
| `011` | `OR` | `A + B` (OR logic) | `0` (bị gate về `0` ở tầng top) | `DECISIONS.md` |
| `100` | `XOR` | `A ⊕ B` | `0` (bị gate về `0` ở tầng top) | `DECISIONS.md` |
| `101` | `NOT` | `~A` (độc lập với `B`) | `0` (bị gate về `0` ở tầng top) | `DECISIONS.md` |
| `110` | `SHL` | `{A[2:0], 0}` (dịch trái chèn `0` vào LSB) | `0` (bit `A3` không đẩy ra `Cout`) | `DECISIONS.md` |
| `111` | `SHR` | `{0, A[3:1]}` (dịch phải chèn `0` vào MSB) | `0` (bit `A0` không đẩy ra `Cout`) | `DECISIONS.md` |

### 1.3. Sizing transistor & Tổ chức phân cấp 5 cấp
- **Kích thước transistor cơ sở (`DECISIONS.md` mục C):** Chiều dài kênh tối thiểu $L = 0.15\ \mu\text{m}$; bề rộng NMOS $W_n = 0.42\ \mu\text{m}$ (`nfet_01v8`) và PMOS $W_p = 0.84\ \mu\text{m}$ (`pfet_01v8`), giữ tỷ lệ bù độ linh động $W_p / W_n = 2:1$.
- **Chiến lược chia sẻ phần cứng & giảm số cổng:**
  - Dùng chung một bộ cộng toàn phần `cell_fa` cho cả `ADD` (`S0=0`, $B' = B$, $C_{\text{in0}} = 0$) và `SUB` (`S0=1`, $B' = \overline{B} = B \oplus 1$, $C_{\text{in0}} = 1$).
  - Hai phép dịch `SHL` / `SHR` không dùng cổng logic mà chỉ đi dây nối chéo `A_prev` (`A[i-1]`, bit biên `0` nối `GND`) và `A_next` (`A[i+1]`, bit biên `3` nối `GND`) vào cây `MUX 8:1` (`6× cell_mux2` transmission-gate + buffer `2× cell_inv`).
  - Các inverter đảo tín hiệu điều khiển (`S0B`, `S1B`, `S2B`) và mạch cổng hóa `Cout = cout_raw · ~(S2 + S1)` (`cell_nor2` + `cell_nand2` + `cell_inv`) đặt dùng chung tại tầng `top_alu4`.

```mermaid
flowchart TD
    L1["Cấp 1 (Leaf Cells): cell_inv (2T), cell_nand2 (4T), cell_nor2 (4T), cell_mux2 (4T TG)"]
    L2["Cấp 2: cell_xor2 = 4 x cell_nand2 (16T)"]
    L3["Cấp 3: cell_fa = 2 x cell_xor2 + 3 x cell_nand2 (44T)"]
    L4["Cấp 4: slice_alu1b = 1 x cell_fa + 2 x cell_xor2 + 1 x cell_nand2 + 1 x cell_nor2 + 5 x cell_inv + 6 x cell_mux2 (118T)"]
    L5["Cấp 5 (Top Chip): top_alu4 = 4 x slice_alu1b + 4 x cell_inv + 1 x cell_nor2 + 1 x cell_nand2 (488T)"]
    L1 --> L2
    L1 --> L4
    L2 --> L3
    L3 --> L4
    L4 --> L5
```

---

## Chương 2 — Môi trường công cụ & Luồng thiết kế

Toàn bộ công việc thiết kế, mô phỏng SPICE, kiểm tra DRC/LVS, trích xuất ký sinh RCX/PEX và kiểm chứng RTL được thực thi thống nhất bên trong container Docker cố định theo Image ID (`scripts/run_eda.sh`), loại bỏ sai lệch phiên bản giữa máy chủ và công cụ EDA.

| Thành phần | Phiên bản / Thông số đo thực tế | Vai trò trong luồng thiết kế | File bằng chứng |
|---|---|---|---|
| Container `IIC-OSIC-TOOLS` | `2026.04`, `hpretl/iic-osic-tools@sha256:2a37a0e0ed9ed562448e574ec3d5380b4803538f36ba025fc75cc1f9cf937c85` | Môi trường thực thi EDA khép kín | `STATE.md`, `logs/T00_env_check.log` |
| PDK Công nghệ | SkyWater `sky130A` (`/foss/pdks/sky130A`) | Thư viện mô hình MOSFET, techfile DRC/PEX & setup LVS | `STATE.md`, `logs/T00_env_check.log` |
| Schematic Capture | `XSCHEM V3.4.8RC` | Vẽ schematic 5 cấp & xuất netlist Pre-Layout / LVS | `logs/T00_env_check.log` |
| Trình mô phỏng SPICE | `ngspice-46` | Mô phỏng Pre-Layout (T20–T25) & Post-Layout PEX / Corners (T50–T52) | `logs/T00_env_check.log` |
| Layout, DRC & RCX PEX | `Magic 8.3 revision 636` | Sinh layout `.mag`, `drc(full)`, xuất GDSII & trích xuất RCX PEX | `logs/T00_env_check.log` |
| Kiểm tra đối chiếu LVS | `Netgen 1.5.318` | Đối chiếu schematic vs layout 5 cấp phân cấp (`sky130A_setup.tcl`) | `logs/T00_env_check.log` |
| Mô phỏng RTL & GLS | `Icarus Verilog version 14.0 (devel) (s20251012-145-g9b0d46b4-dirty)` | Kiểm chứng ngược hành vi RTL & GLS 2048 vector (T70–T72) | `logs/T70_rtl_exhaustive.log` |
| Công cụ kiểm tra tĩnh | `Verilator 5.046 2026-02-28 rev v5.046` | Có sẵn trong container 2026.04 | `logs/T70_rtl_exhaustive.log` |
| Tổng hợp logic tham khảo | `Yosys 0.64 (git sha1 6d2c445ae)` + `sky130_fd_sc_hd__tt_025C_1v80.lib` | Tổng hợp tham khảo sang standard cell (T72) | `logs/T70_rtl_exhaustive.log`, `logs/T72_yosys_gls.log` |

---

## Chương 3 — Thiết kế Schematic & Mô phỏng Pre-Layout (`T10–T25`)

### 3.1. Cấu trúc mạch transistor toàn chip (`top_alu4`)
Netlist schematic top-level (`sim/pre_layout/top_alu4.spice` và `verification/lvs/top_alu4_sch.spice`) gồm **10 subcell cấp top** (`4× slice_alu1b`, `4× cell_inv`, `1× cell_nor2`, `1× cell_nand2`), trải phẳng thành **488 MOSFET** cân bằng tuyệt đối gồm **244 PMOS (`pfet_01v8`)** và **244 NMOS (`nfet_01v8`)**, giao tiếp qua 18 chân ngoại vi (`A0..A3`, `B0..B3`, `S0..S2`, `Result0..Result3`, `Cout`, `VDD`, `GND`).

### 3.2. Kiểm chứng hồi quy chức năng 8 phép toán (T23)
Testbench hồi quy thống nhất kiểm tra **24 vector (`V00..V23`, tổng 120 bit ngõ ra)** phủ đủ 8 opcode và các trường hợp biên tại góc `tt`, $V_{DD} = 1.8\ \text{V}$, $T = 27\ ^\circ\text{C}$, $C_L = 10\ \text{fF}$ (`logs/T23_ngspice.log`, `reports/t23_regression_table.md`):
- **Kết quả:** Đạt **24 / 24 vector (120 / 120 bit = 100.00%)** khớp chuẩn vàng toán học Python (`scripts/verify_t23_regression.py`).
- **Biên độ điện áp ngõ ra:** Mức logic `0` nằm trong khoảng **`0.144 µV – 3.578 µV`**; mức logic `1` đạt **`1.8000 V – 1.8000 V`** (lề nhiễu đạt gần tuyệt đối, biên độ rail-to-rail sạch).

### 3.3. Đo trễ đường găng & chuỗi lan truyền Carry (T24)
Kịch bản đường găng: giữ chế độ `ADD` (`S = 000`), `A = 1111`, cho `B` chuyển `0000 → 0001 → 0000` (`B0` đảo `0 → 1 → 0` tại $20\ \text{ns}$ và $40\ \text{ns}$, làm carry lan truyền nối tiếp qua cả 4 slice $0 \to 1 \to 2 \to 3$, khiến `Result` đổi `1111 ↔ 0000` và `Cout` đổi `0 ↔ 1`).

- **Chuỗi thời điểm 50% $V_{DD}$ (`logs/T24_ngspice.log`):**
  $$t_{B0} = 20.0500\ \text{ns} < t_{c1} = 20.2601\ \text{ns} < t_{c2} = 20.3758\ \text{ns} < t_{c3} = 20.4922\ \text{ns} < t_{\text{Cout}} = 20.7152\ \text{ns} < t_{R3} = 20.8632\ \text{ns}$$
  Chuỗi carry lan truyền **đơn điệu chặt**, chứng minh `B0 → Result3` là đường găng thực sự dài nhất của ALU.
- **Trễ truyền lan & thời gian chuyển sườn Pre-Layout (`tt`, $1.8\ \text{V}$, $27\ ^\circ\text{C}$, $C_L = 10\ \text{fF}$):**
  - `Result3`: $t_{\text{PHL}} = 813.163\ \text{ps}$, $t_{\text{PLH}} = 832.017\ \text{ps}$, **$t_{\text{pd,R3}} = 822.590\ \text{ps}$** ($t_f = 101.385\ \text{ps}$, $t_r = 144.905\ \text{ps}$), tương đương $f_{\text{max,comb}} = 1 / t_{\text{pd,R3}} = 1215.67\ \text{MHz}$.
  - `Cout`: $t_{\text{PLH}} = 665.234\ \text{ps}$, $t_{\text{PHL}} = 670.872\ \text{ps}$, **$t_{\text{pd,Cout}} = 668.053\ \text{ps}$** ($t_r = 146.433\ \text{ps}$, $t_f = 100.162\ \text{ps}$).

![Dạng sóng đường găng và chuỗi carry Pre-Layout (T24)](t24_critical_path_waveform.png)

### 3.4. Công suất, năng lượng & PDP Pre-Layout (T25)
Kết quả đo từ nguồn `Vvdd = 1.8 V` cấp riêng cho `Xalu` trên hai kịch bản `crit` (`logs/T25_ngspice_crit.log`) và `reg` 24 vector trong `0–480 ns` (`logs/T25_ngspice_reg.log`):

| Chỉ số công suất / năng lượng Pre-Layout (`tt`, $1.8\ \text{V}$, $27\ ^\circ\text{C}$) | Giá trị đo | Đơn vị | Nguồn log |
|---|---|---|---|
| Công suất tĩnh trung bình $P_{\text{stat,avg}}$ (`p_stat_0 = 79.5436 nW`, `p_stat_1 = 111.249 nW`) | **`95.3962`** | `nW` | `logs/T25_ngspice_crit.log` |
| Công suất trung bình đường găng $P_{\text{avg,crit}}$ (`p_peak_crit = 933.113 µW`) | **`19.3451`** | `µW` | `logs/T25_ngspice_crit.log` |
| Năng lượng chuyển mạch TB $E_{\text{sw,avg}}$ (`e_rise = 343.562 fJ`, `e_fall = 426.355 fJ`) | **`384.959`** | `fJ` | `logs/T25_ngspice_crit.log` |
| Tích trễ-công suất đường găng $\text{PDP}_{\text{crit}} = P_{\text{avg,crit}} \times t_{\text{pd,R3}}$ | **`15.9131`** | `fJ` | `logs/T25_ngspice_crit.log` |
| Công suất TB chuỗi 24 vector $P_{\text{avg,reg}}$ (`p_peak_reg = 4.42845 mW`) | **`26.1112`** | `µW` | `logs/T25_ngspice_reg.log` |
| Tổng năng lượng 24 vector $E_{\text{total,reg}}$ (`e_per_vec = 521.700 fJ`) | **`12.5208`** | `pJ` | `logs/T25_ngspice_reg.log` |
| $\text{PDP}_{\text{reg}} = P_{\text{avg,reg}} \times t_{\text{pd,R3}}$ | **`21.4788`** | `fJ` | `logs/T25_ngspice_reg.log` |

Phân rã năng lượng tiêu thụ theo 8 phép toán (`60 ns`/phép trong `logs/T25_ngspice_reg.log`) cho thấy tổng cộng các phép đạt `12.5223 pJ` (`100.01%` so với `e_total_reg = 12.5208 pJ` do sai số biên cửa sổ tích phân nhỏ hơn `0.02%`): **`SUB`** tiêu thụ cao nhất (`2.30121 pJ` = `18.38%`, $P_{\text{SUB}} = 38.3535\ \mu\text{W}$), tiếp đến là **`OR`** (`2.16655 pJ` = `17.30%`), **`XOR`** (`1.76363 pJ` = `14.09%`), **`SHR`** (`1.54345 pJ` = `12.33%`), **`AND`** (`1.51417 pJ` = `12.09%`), **`NOT`** (`1.36677 pJ` = `10.92%`), **`SHL`** (`1.24359 pJ` = `9.93%`) và thấp nhất là **`ADD`** (`0.62291 pJ` = `4.98%`, $P_{\text{ADD}} = 10.3819\ \mu\text{W}$).

![Dạng sóng công suất tức thời đường găng Pre-Layout (T25)](t25_power_waveform.png)

---

## Chương 4 — Thiết kế Layout phân cấp & Sign-off DRC/LVS (`T30–T41`, `T903`)

### 4.1. Quy chuẩn chiều cao cell & phân tầng kim loại (`docs/layout_rules.md`)
Toàn bộ các cell chuẩn cấp 1–3 tuân thủ chiều cao chuẩn **$H_{\text{cell}} = 3.600\ \mu\text{m}$** từ $Y = 0.000$ đến $Y = 3.600\ \mu\text{m}$ với hai thanh nguồn `metal1` ngang bề rộng $0.480\ \mu\text{m}$ (`GND` tại $Y = [0.000, 0.480]\ \mu\text{m}$, `VDD` tại $Y = [3.120, 3.600]\ \mu\text{m}$), `P-tap` nằm gọn dưới ray `GND` ($Y = [0.000, 0.380]$), `N-tap` dưới ray `VDD` ($Y = [2.900, 3.180]$), kênh `NMOS` tại $Y = [0.650, 1.070]$ ($W_n = 0.420\ \mu\text{m}$) và `PMOS` tại $Y = [1.700, 2.540]$ ($W_p = 0.840\ \mu\text{m}$) trong vùng `nwell` $Y = [1.450, 3.600]$. Hệ thống đi dây 4 lớp kim loại trực giao: `locali` nối nội bộ leaf cell; `metal1` ray nguồn & chân leaf; `metal2` đi dây dọc giữa các leaf cell; `metal3` track ngang `cell_fa` & pin I/O bit-slice; `metal4` bus trục dọc (`S0..S2B`, dịch bit `A_prev`/`A_next` và cầu nối vượt).

### 4.2. Bảng tổng hợp 8 khối Layout, Thiết bị, DRC & LVS Sign-off
Toàn bộ các thông số sau được đọc trực tiếp từ file `.mag`, `_lay.spice`, `_drc.rpt` và `_lvs.rpt` qua `scripts/build_t60_data_package.py` (`reports/t60_report_data.md` §3):

| Khối (`cell/slice/top`) | Cấp phân cấp | Kích thước `W × H` (µm) | Diện tích (µm²) | Subcells | PMOS | NMOS | Tổng MOSFET | Số Ports | DRC (`drc(full)`) | LVS (Netgen 1.5.318) |
|---|---|---|---|---:|---:|---:|---:|---:|---|---|
| `cell_inv` | Cấp 1 (Leaf) | `2.000 × 3.600` | `7.200` | `0` | `1` | `1` | **`2`** | `4` | `0` lỗi (CLEAN) | `PASS` (`Circuits match uniquely.`) |
| `cell_nand2` | Cấp 1 (Leaf) | `3.000 × 3.600` | `10.800` | `0` | `2` | `2` | **`4`** | `5` | `0` lỗi (CLEAN) | `PASS` (`Circuits match uniquely.`) |
| `cell_nor2` | Cấp 1 (Leaf) | `3.000 × 3.600` | `10.800` | `0` | `2` | `2` | **`4`** | `5` | `0` lỗi (CLEAN) | `PASS` (`Circuits match uniquely.`) |
| `cell_mux2` | Cấp 1 (Leaf) | `4.900 × 3.600` | `17.640` | `0` | `2` | `2` | **`4`** | `7` | `0` lỗi (CLEAN) | `PASS` (`Circuits match uniquely.`) |
| `cell_xor2` | Cấp 2 | `12.000 × 3.600` | `43.200` | `4` | `8` | `8` | **`16`** | `5` | `0` lỗi (CLEAN) | `PASS` (`Circuits match uniquely.`) |
| `cell_fa` | Cấp 3 | `33.000 × 3.600` | `118.800` | `5` | `22` | `22` | **`44`** | `7` | `0` lỗi (CLEAN) | `PASS` (`Circuits match uniquely.`) |
| `slice_alu1b` | Cấp 4 (Slice) | `49.000 × 18.950` | `928.550` | `16` | `59` | `59` | **`118`** | `15` | `0` lỗi (CLEAN) | `PASS` (`Circuits match uniquely.`) |
| `top_alu4` | Cấp 5 (Top) | `53.000 × 100.950` | **`5350.350`** (core `4684.400`) | `10` | `244` | `244` | **`488`** | `18` | `0` lỗi (CLEAN) | `PASS` (`Circuits match uniquely.`) |

- **Diện tích chip hoàn chỉnh `top_alu4`:** Bounding box toàn chip tính cả các chân I/O ngoại vi đạt **`53.000 × 100.950 µm = 5350.350 µm²`**; vùng lõi tích cực (`[0.000, 49.000] × [3.200, 98.800] µm`) đạt **`49.000 × 95.600 µm = 4684.400 µm²`**.
- **GDSII Sign-off (`T40`):** Xuất thành công file GDSII phân cấp [`layout/top/top_alu4.gds`](../layout/top/top_alu4.gds) (**`82166` bytes**, `sha256: 922315f1d07669ee1a061d9aff324af7cf8e1b700d6bbca97d4d1d9dfc795ba1`), chứa đủ cả 8 cell với **0 lỗi offgrid/CIF**, **0 lỗi DRC** (`drc style drc(full)` + `drc euclidean on`) và **Netgen LVS `Circuits match uniquely.`** trên cả 5 cấp phân cấp (`verification/lvs/top_alu4_lvs.rpt`).

### 4.3. Hình ảnh minh chứng Layout 8 khối (7 ảnh `reports/t903/` + Layout toàn chip `top_alu4`)

| Cell `cell_inv` (2T, `2.000 × 3.600 µm`) | Cell `cell_nand2` (4T, `3.000 × 3.600 µm`) |
|---|---|
| ![Layout cell_inv](t903/cell_inv_layout.png) | ![Layout cell_nand2](t903/cell_nand2_layout.png) |

| Cell `cell_nor2` (4T, `3.000 × 3.600 µm`) | Cell `cell_mux2` (4T TG, `4.900 × 3.600 µm`) |
|---|---|
| ![Layout cell_nor2](t903/cell_nor2_layout.png) | ![Layout cell_mux2](t903/cell_mux2_layout.png) |

![Layout cell_xor2 (4 x cell_nand2 = 16T, 12.000 x 3.600 um)](t903/cell_xor2_layout.png)

![Layout cell_fa (2 x cell_xor2 + 3 x cell_nand2 = 44T, 33.000 x 3.600 um)](t903/cell_fa_layout.png)

![Layout slice_alu1b (16 subcells = 118T, 49.000 x 18.950 um)](t903/slice_alu1b_layout.png)

![Layout toàn chip top_alu4 (10 subcells = 488T, 53.000 x 100.950 um, 18 ports)](t38_top_alu4_layout.png)

---

## Chương 5 — Phân tích Post-Layout PEX & Góc quy trình (`T50–T53`)

### 5.1. Trích xuất ký sinh RCX/PEX & Hồi quy Post-Layout (`T50`, `T51`)
- **Trích xuất ký sinh (`scripts/extract_pex.sh`, `logs/T50_pex.log`):** Magic 8.3.636 thực hiện flatten trong bộ nhớ kết hợp `extract do unique`, `extract do resistance`, `extresist simplify off`, `extresist threshold 10000`, `ext2spice lvs`, `ext2spice cthresh 0.1`, `ext2spice extresist on` xuất netlist RCX `sim/post_layout/top_alu4_pex.spice` (`208529` bytes, `4262` dòng) giữ nguyên đủ 18/18 pin kết nối thật, **488 MOSFET** (`244P + 244N`), cùng **`1174` tụ ký sinh `C*`** (tổng **$C_{\text{par}} = 879.633410\ \text{fF}$**, min `0.102150 fF`, max `232.270000 fF`) và **`2594` điện trở ký sinh `R*`** (min `0.002189 Ω`, max `89602.90 Ω`, avg `532.061878 Ω`).
- **Hồi quy chức năng Post-Layout PEX (`logs/T51_pex_regression.log`):** Giữ nguyên toàn bộ 24 vector của T23, đạt **24 / 24 vector (120 / 120 bit = 100.00%)** khớp chuẩn vàng; mức `0` đạt **`1.047 µV – 1.985 µV`** (`< 2.0 µV`), mức `1` đạt **`1.8000 V`**.
- **Chuỗi thời điểm carry PEX (`tt`, `logs/T51_pex_critical_path.log`):**
  $$t_{B0} = 20.0500\ \text{ns} < t_{c1} = 20.5280\ \text{ns} < t_{c2} = 20.7744\ \text{ns} < t_{c3} = 21.0234\ \text{ns} < t_{\text{Cout}} = 21.3940\ \text{ns} < t_{R3} = 21.7668\ \text{ns}$$
  Tại góc `tt`, $t_{\text{pd,R3}}$ tăng từ `822.590 ps` (Pre-Layout) lên **`1755.04 ps`** (`2.134×`), và $t_{\text{pd,Cout}}$ tăng từ `668.053 ps` lên **`1370.93 ps`** (`2.052×`).

![So sánh dạng sóng đường găng Pre-Layout vs Post-Layout PEX (T51)](t51_pex_critical_path_waveform.png)

### 5.2. Ma trận 6 trường hợp: Pre-Layout vs Post-Layout PEX × Góc quy trình `ff / tt / ss` (`T52`, `T53`)
Dữ liệu đọc trực tiếp từ `reports/t53_comparison_metrics.csv` ($V_{DD} = 1.8\ \text{V}$, $T = 27\ ^\circ\text{C}$, $C_L = 10\ \text{fF}$):

| Trường hợp | Luồng | Góc | `tpd_r3` (`ps`) | `tpd_cout` (`ps`) | `tr_r3` / `tf_r3` (`ps`) | `fmax_comb` (`MHz`) | `p_stat_avg` (`nW`) | `p_avg_crit` (`µW`) | `e_sw_avg` (`fJ`) | `p_peak_crit` (`µW`) | **`pdp_crit`** (`fJ`) |
|---|---|---|---:|---:|---|---:|---:|---:|---:|---:|---:|
| `Pre_ff` | Pre-Layout | `ff` | `586.12` | `483.31` | `113.07` / `81.27` | `1706.14` | `2390.25` | `21.52` | `395.13` | `1202.73` | **`12.62`** |
| `Pre_tt` | Pre-Layout | `tt` | **`822.59`** | **`668.05`** | `144.91` / `101.39` | `1215.67` | `95.40` | `19.35` | `384.96` | `933.11` | **`15.91`** |
| `Pre_ss` | Pre-Layout | `ss` | `1260.34` | `1008.32` | `203.27` / `136.57` | `793.44` | `13.09` | `19.48` | `388.92` | `649.61` | **`24.55`** |
| `Post_ff` | Post-Layout PEX | `ff` | `1263.54` | `1003.35` | `164.24` / `109.92` | `791.43` | `2387.77` | `37.65` | `717.88` | `964.82` | **`47.58`** |
| `Post_tt` | Post-Layout PEX | `tt` | **`1755.04`** | **`1370.93`** | `204.47` / `135.09` | `569.79` | `92.49` | `35.21` | `702.39` | `734.63` | **`61.80`** |
| `Post_ss` | Post-Layout PEX | `ss` | **`2663.67`** | `2045.23` | `277.54` / `179.90` | `375.42` | `9.88` | `35.35` | `706.20` | `539.82` | **`94.15`** |

![So sánh trễ, rò tĩnh, năng lượng động và PDP trên 6 góc Pre/Post x ff/tt/ss (T53)](t53_delay_pdp_corners.png)

### 5.3. Phân rã 4 chặng đường găng & Phân tích vật lý (`T53`)

| Trường hợp | `B0 → c1` (`ps` / `%`) | `c1 → c2` (`ps` / `%`) | `c2 → c3` (`ps` / `%`) | `c3 → Result3` (`ps` / `%`) | `tphl_r3` (`ps`) | `c3 → Cout` (`ps`) |
|---|---|---|---|---|---:|---:|
| `Pre_ff` | `153.44` (`26.4%`) | `83.12` (`14.3%`) | `83.67` (`14.4%`) | `261.81` (`45.0%`) | `582.04` | `160.73` |
| `Pre_tt` | `210.12` (`25.8%`) | `115.64` (`14.2%`) | `116.45` (`14.3%`) | `370.95` (`45.6%`) | `813.16` | `223.02` |
| `Pre_ss` | `313.10` (`25.2%`) | `177.30` (`14.3%`) | `178.02` (`14.3%`) | `574.72` (`46.2%`) | `1243.14` | `339.52` |
| `Post_ff` | `355.87` (`28.6%`) | `180.13` (`14.5%`) | `181.66` (`14.6%`) | `524.71` (`42.2%`) | `1242.38` | `267.07` |
| `Post_tt` | `478.00` (`27.8%`) | `246.45` (`14.4%`) | `248.99` (`14.5%`) | `743.32` (`43.3%`) | `1716.76` | `370.58` |
| `Post_ss` | `701.25` (`27.0%`) | `368.91` (`14.2%`) | `373.52` (`14.4%`) | `1153.35` (`44.4%`) | `2597.04` | `560.19` |

![Phân rã 4 chặng đường găng carry Pre vs Post x ff/tt/ss (T53)](t53_carry_stage_breakdown.png)

- **Tác động ký sinh R+C (`[ĐO ĐƯỢC]` & `[SUY LUẬN]`):** So với Pre-Layout, `1174` tụ ký sinh (`~879.63 fF` tụ dây `metal1..metal4` + tụ ghép giữa bus song song, lớn gấp nhiều lần tải ngoài `5 × 10 fF`) và `2594` điện trở dây dẫn làm $t_{\text{pd,R3}}$ tăng đồng đều **`2.113× – 2.156×`** và năng lượng động $E_{\text{sw,avg}}$ tăng **`1.816× – 1.825×`**; ngược lại, $t_r/t_f$ bị kéo dãn (`+32..45%`) cộng sụt áp RC trên lưới nguồn làm các tầng lệch pha chuyển mạch nên $P_{\text{peak,crit}}$ giảm **`~17–21%`** (`0.787×` tại `tt`).
- **Biến thiên rò tĩnh `ff / ss` (`182.6×` Pre, `241.6×` PEX):** Trong khi `p_stat_avg` giữa Pre và Post tại cùng góc gần như tương đương (`~2.39 µW` ở `ff`), sự sụt giảm ngưỡng $V_{\text{th}}$ ở góc `ff` làm dòng rò dưới ngưỡng tăng theo hàm mũ hơn hai bậc độ lớn trên 488 MOSFET (`9.88 nW` ở `Post_ss` lên `2387.77 nW` ở `Post_ff`).
- **Nút cổ chai đường găng & 3 đề xuất tối ưu:** Chặng cuối **`c3 → Result3`** chiếm tới **`42.2%–46.2%`** tổng trễ (`743.32 ps` ở `Post_tt`, chậm hơn `2.006×` nhánh `c3 → Cout`) do tín hiệu phải qua 7 tầng nối tiếp (gồm 3 tầng MUX truyền dẫn thụ động nối tiếp không khuếch đại trung gian); chặng đầu **`B0 → c1`** chiếm **`25.2%–28.6%`** (`478.00 ps`) do vướng `Xxor_b` (`4× cell_nand2`) trước khi vào `Xfa0`. **3 đề xuất cho thế hệ kế tiếp:** (1) Thay/tách cây `MUX 8:1` TG 3 tầng bằng cổng CMOS tĩnh hoặc chèn đệm tăng kích thước `Xbuf1/Xbuf2`; (2) Chuyển bộ cộng `XOR2-NAND2` sang Mirror-FA hoặc Carry-Lookahead (Prefix PG) 4-bit; (3) Mở rộng bề rộng dây dọc `metal3/metal4` bus `S0..S2`, tăng cặp `via2/via3` kép ở nút găng và nới khoảng cách 7 track `metal2` trong `Channel 2` để hạ $C_{\text{coupling}}$.

---

## Chương 6 — Kiểm chứng ngược RTL & So sánh tham khảo Yosys (`T70–T72`)

### 6.1. Tuyên bố phương pháp luận
- **Bản chất kiểm chứng ngược (`T70–T71`):** Mô hình Verilog hành vi [`rtl/src/alu4_rtl.v`](../rtl/src/alu4_rtl.v) (`75` dòng, ánh xạ 1:1 cổng logic `A[3:0]`, `B[3:0]`, `S[2:0]`, `Result[3:0]`, `Cout` từ `verification/lvs/top_alu4_sch.spice`) được xây dựng **sau khi hoàn tất thiết kế full-custom `top_alu4`** để làm chuẩn tham chiếu hành vi ngược (*reverse behavioral reference verification*), không phải điểm khởi đầu của quy trình thiết kế.
- **Tính chất tham khảo của tổng hợp Yosys (`T72`):** Netlist chuẩn cell tổng hợp tự động từ `alu4_rtl.v` bằng Yosys 0.64 + thư viện `sky130_fd_sc_hd` chỉ dùng để **so sánh tham khảo (benchmark)** với mạch full-custom, tuyệt đối không thay thế kết quả `top_alu4` đã sign-off ở Chương 3–5.

### 6.2. Kết quả kiểm chứng RTL vét cạn (`T70`) & Đối chiếu 3 chiều (`T71`)
- **Kiểm chứng vét cạn 2048 vector (`T70`, `logs/T70_rtl_exhaustive.log`, `rtl/results/t70_summary.md`):** Quét toàn bộ $8 \times 16 \times 16 = 2048$ tổ hợp (`Icarus Verilog 14.0`, `iverilog -Wall` & `vvp` thoát mã `0`), đối chiếu với mô hình vàng Python `golden_model_alu4` đạt **2048 / 2048 vector (10240 / 10240 bit = 100.00%)** (`ADD`: 120 vector `Cout=1`; `SUB`: 136 vector `Cout=1`; 6 phép còn lại: `0` vector `Cout=1`) và **13 / 13 trường hợp biên PASS** (`ADD 0+0/15+1/15+15`, `SUB 0-0/0-1/5-5/15-0`, `NOT` với `B=0` vs `B=15`, `SHL 8/15`, `SHR 1/15`).
- **Đối chiếu 3 chiều (`T71`, `rtl/results/t71_rtl_vs_ngspice.md`, `logs/T71_rtl_vs_ngspice.log`):** Trên đúng 24 vector hồi quy `V00..V23` của T23 (ngưỡng `0.9 V`):
  - `RTL (alu4_rtl.v) vs Pre-Layout Ngspice (T23)`: **24 / 24 vector (120 / 120 bit = 100.00%)** khớp hoàn toàn.
  - `RTL (alu4_rtl.v) vs Post-Layout PEX Ngspice (T51)`: **24 / 24 vector (120 / 120 bit = 100.00%)** khớp hoàn toàn.

### 6.3. Tổng hợp tham khảo Yosys + GLS & So sánh với Full-Custom `top_alu4` (`T72`)
Tổng hợp `rtl/src/alu4_rtl.v` qua `rtl/synth/synth_alu4.ys` với `/foss/pdks/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib` (góc `tt`, `25 °C`, `1.80 V`) sinh `rtl/synth/alu4_synth_sky130.v` (`7534` bytes, `YOSYS_EXIT: 0`), sau đó mô phỏng Gate-Level vét cạn (`iverilog -Wall -DFUNCTIONAL -DUNIT_DELAY=#1` kèm `primitives.v` & `sky130_fd_sc_hd.v`, `GLS_VVP_EXIT: 0`) đạt **2048 / 2048 vector (10240 / 10240 bit = 100.00%)** khớp RTL T70 & mô hình vàng Python (`rtl/results/t72_synth_vs_custom.md`).

| Tiêu chí | Yosys 0.64 + `sky130_fd_sc_hd` (**Tham khảo**, pre-P&R) | Full-Custom `top_alu4` (**Thiết kế chính thức T38/T41**) | Ghi chú kỹ thuật & Nguồn kiểm chứng |
|---|---|---|---|
| Phương pháp thiết kế | Tổng hợp tự động từ RTL hành vi (`alu4_rtl.v`) | Thủ công từ mức transistor → cell → slice → top | RTL là mô hình kiểm chứng ngược (`T70`) |
| Số cell / cấu trúc | **`66` standard cells** (`26` loại, `0` unmapped) | `10` subcell top (`4× slice_alu1b`, `4× inv`, `1× nor2`, `1× nand2`; phẳng `64` cell) | `alu4_synth_sky130.v` vs `top_alu4_lvs.rpt` |
| Tổng số MOSFET | **`460` MOSFET** (`229N + 231P`) | **`488` MOSFET** (`244N + 244P`) | Đếm từ `.spice`/`.cdl` PDK (khớp `26/26` loại) vs `top_alu4_lay.spice` |
| Diện tích (µm²) | **`401.635` µm²** (`401.635200` µm², *chỉ tổng `area` 66 cell trong `.lib` pre-P&R*) | **`5350.350` µm²** tổng chip (`4684.400` µm² core, *layout thực tế đã P&R 4 lớp kim loại*) | **Không so trực tiếp 1:1** giữa cell area pre-P&R và GDSII sau P&R |
| Lưu ý & Mức xác minh | Chỉ xác minh logic GLS (`0-delay`/`unit-delay`); có dùng 5 cell `lpflow_*` vì chưa đặt `dont_use` | Đã sign-off **DRC=0**, **LVS 5 cấp**, **RCX PEX + góc `ff/tt/ss`** | Chỉ thiết kế full-custom có dữ liệu vật lý hoàn chỉnh |

---

## Chương 7 — Kết luận & Tài liệu tham chiếu chính thức

### 7.1. Tổng kết kết quả đạt được
Đồ án đã hoàn thành thiết kế, kiểm chứng và sign-off đầy đủ cho vi mạch **ALU 4-bit Full-Custom trên SkyWater `sky130A`**:
1. **Chức năng 100% chính xác ở mọi mức trừu tượng:** Đạt **24/24 vector (120/120 bit)** trên cả Pre-Layout (`T23`), Post-Layout PEX (`T51`), đối chiếu 3 chiều với RTL (`T71`), và **2048/2048 vector (100.00%)** trên cả RTL (`T70`) lẫn Gate-Level sau tổng hợp tham khảo (`T72`).
2. **Thiết kế vật lý sạch Sign-off:** Bố trí phân cấp 5 cấp chuẩn hóa từ `H_cell = 3.600 µm` lên chip `top_alu4` diện tích **`5350.350 µm²`** (core `4684.400 µm²`), **488 MOSFET (`244P + 244N`)**, đạt **0 lỗi DRC (`drc(full)`)**, **LVS `Circuits match uniquely.`** trên cả 8 khối và xuất thành công GDSII `layout/top/top_alu4.gds` (`82166` bytes).
3. **Định lượng đầy đủ hiệu năng Pre vs Post × Corners:** Xác định chính xác đường găng `B0 → Result3` với $t_{\text{pd,R3}} = 822.590\ \text{ps}$ (Pre `tt`), tăng lên $1755.04\ \text{ps}$ (Post PEX `tt`) và $2663.67\ \text{ps}$ (Post PEX `ss`) do `1174` tụ (`879.63 fF`) và `2594` điện trở ký sinh; đồng thời chỉ rõ hai nút cổ chai (`c3 → Result3` chiếm `42.2–46.2%`, `B0 → c1` chiếm `25.2–28.6%`) cùng 3 hướng cải tiến kiến trúc cho thế hệ sau.

### 7.2. Danh mục tài liệu tham chiếu chính thức
1. **IIC-OSIC-TOOLS (Môi trường EDA Container 2026.04):** [https://github.com/iic-jku/iic-osic-tools](https://github.com/iic-jku/iic-osic-tools)
2. **SkyWater SKY130 PDK (`sky130A` Rules & Devices):** [SKY130 PDK Documentation](https://skywater-pdk.readthedocs.io/en/main/), [Periphery Design Rules](https://skywater-pdk.readthedocs.io/en/main/rules/periphery.html), [Device Details](https://skywater-pdk.readthedocs.io/en/main/rules/device-details.html)
3. **Magic VLSI Layout Tool & PEX Extraction:** [Magic User Guide](https://opencircuitdesign.com/magic/userguide.html), [Magic How-To](https://opencircuitdesign.com/magic/howto.html), [Magic `ext` Reference](https://opencircuitdesign.com/magic/commandref/ext.html), [Magic `ext2spice` Reference](https://opencircuitdesign.com/magic/commandref/ext2spice.html)
4. **Netgen LVS:** [Netgen Official Reference](https://opencircuitdesign.com/netgen/reference.html)
5. **Ngspice 46:** [Ngspice 46 User's Manual](https://ngspice.sourceforge.io/docs/ngspice-46-manual.pdf)
6. **Icarus Verilog (`iverilog` / `vvp`):** [iverilog(1) — Ubuntu Manpages](https://manpages.ubuntu.com/manpages/tenacious/man1/iverilog.1.html)
7. **Yosys & Standard-Cell Technology Mapping:** [Yosys Open SYnthesis Suite](https://yosyshq.net/yosys/), [Technology Mapping — ChipVerify](https://chipverify.com/rtl-synthesis/technology-mapping), [Yosys Logic Synthesis](https://blinknbuild.in/courses/asic-vlsi-flow/vol02-yosys-synthesis.html)
8. **Hồ sơ bằng chứng nội bộ dự án:** [`t60_report_data.md`](t60_report_data.md), [`DECISIONS.md`](../DECISIONS.md), [`docs/layout_rules.md`](../docs/layout_rules.md), [`RR_T53.md`](RR_T53.md), [`RR_T72.md`](RR_T72.md)
