# T72 — SO SÁNH THAM KHẢO: TỔNG HỢP YOSYS (`sky130_fd_sc_hd`) VS FULL-CUSTOM (`top_alu4`)

> **LƯU Ý QUAN TRỌNG:** Toàn bộ số liệu tổng hợp tự động bằng Yosys + thư viện `sky130_fd_sc_hd` trong tài liệu này **chỉ mang tính so sánh tham khảo (benchmark)**, **KHÔNG** thay thế cho thiết kế full-custom thủ công `top_alu4` (T00–T53) của đồ án.

## 1. Kiểm chứng Gate-Level Simulation (GLS) vét cạn 2048 vector
- Netlist tổng hợp: `rtl/synth/alu4_synth_sky130.v` (`66` standard cells thuộc `26` loại, `0` cell chưa map).
- Thư viện Liberty dùng để tổng hợp: `/foss/pdks/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib` (góc `tt`, `25 °C`, `1.80 V`).
- Thư viện Verilog GLS (`iverilog -Wall -DFUNCTIONAL -DUNIT_DELAY=#1`): `primitives.v` + `sky130_fd_sc_hd.v`.
- Kết quả đối chiếu `rtl/results/t72_gls_exhaustive.csv` vs `rtl/results/t70_rtl_exhaustive.csv` (T70): **2048 / 2048** vector (**10240 / 10240** bit = **100.00%**).
- Kết quả đối chiếu `rtl/results/t72_gls_exhaustive.csv` vs `scripts/verify_t23_regression.py::golden_model_alu4`: **2048 / 2048** vector (**10240 / 10240** bit = **100.00%**).

| S[2:0] | Phép toán | GLS vs RTL (T70) | GLS vs Golden Python | Số vector `Cout=1` |
|---|---|---|---|---|
| `000` | `ADD` | `256/256` | `256/256` | `120` |
| `001` | `SUB` | `256/256` | `256/256` | `136` |
| `010` | `AND` | `256/256` | `256/256` | `0` |
| `011` | `OR` | `256/256` | `256/256` | `0` |
| `100` | `XOR` | `256/256` | `256/256` | `0` |
| `101` | `NOT` | `256/256` | `256/256` | `0` |
| `110` | `SHL` | `256/256` | `256/256` | `0` |
| `111` | `SHR` | `256/256` | `256/256` | `0` |

## 2. Bảng so sánh tham khảo: Yosys Standard-Cell (`sky130_fd_sc_hd`) vs Full-Custom (`top_alu4`)
| Tiêu chí | Yosys + `sky130_fd_sc_hd` (Tham khảo, pre-P&R) | Full-Custom `top_alu4` (Thiết kế chính thức T38/T41) | Chênh lệch / Ghi chú nguồn |
|---|---|---|---|
| Phương pháp thiết kế | Tổng hợp logic tự động từ `rtl/src/alu4_rtl.v` (Yosys 0.64 + ABC) | Thủ công từ mức transistor → cell → slice → top (Xschem/Magic/Netgen) | RTL là mô hình kiểm chứng ngược (`T70`) |
| Số cell tiêu chuẩn / khối | `66` standard cells (`26` loại) | `10` subcell top (`4× slice_alu1b`, `4× inv`, `1× nor2`, `1× nand2`; phẳng `64` cell cơ bản) | Nguồn: `alu4_synth_sky130.v` vs `top_alu4_lvs.rpt` |
| Tổng số MOSFET | **`460` MOSFET** (`229N + 231P`) | **`488` MOSFET** (`244N + 244P`) | Bản Yosys ít hơn `5.7%` về số lượng (`460` vs `488`); nguồn: `.spice`/`.cdl` PDK vs `top_alu4_lay.spice` |
| Diện tích (µm²) | **`401.635` µm²** *(chỉ tổng `area` của 66 cell trong `.lib`, **chưa gồm** dây nối, tap/welltap, decap, filler, vòng nguồn & hệ số chiếm chỗ P&R)* | **`5350.350` µm²** tổng chip (`53.000 × 100.950` µm); vùng lõi **`4684.400` µm²** (`49.000 × 95.600` µm) *(layout thực tế đã P&R, 4 lớp kim loại)* | **Không so trực tiếp 1:1** giữa pre-P&R cell area và post-P&R GDSII area; nguồn: `stat -liberty` vs `RR_T38.md` |
| Mức xác minh vật lý | Chỉ xác minh logic Gate-Level 0-delay/unit-delay (`GLS`) | Đã qua **DRC = 0** (Magic `drc(full)`), **LVS match uniquely** (5 cấp), **RCX PEX + góc `tt/ss/ff`** (`T40–T53`) | Chỉ bản full-custom có dữ liệu layout & ký sinh thật |

### Ghi chú kỹ thuật về so sánh tham khảo
1. **Vì sao số transistor bản Yosys ít hơn (`460` vs `488`):** Kiến trúc full-custom dùng topology cố định theo `slice_alu1b` (dùng 6× `cell_mux2` transmission-gate và 1× `cell_fa` 44T trên mỗi bit) tối ưu tính mô-đun đều đặn và tự động hóa phân cấp; trong khi Yosys/ABC tối ưu trực tiếp bảng chân trị phẳng của 8 opcode thành các cổng phức hợp (AOI/OAI, `maj3`, `xnor2`) nên rút gọn số transistor logic tổ hợp.
2. **Lưu ý về các cell `lpflow_*`:** Script tổng hợp dùng thẳng `read_liberty -lib` theo quy chuẩn lệnh chuẩn không khai báo danh sách `dont_use`, do đó ABC đã chọn 1× `sky130_fd_sc_hd__lpflow_inputiso1p_1` và 4× `sky130_fd_sc_hd__lpflow_isobufsrc_1` để tối ưu hàm mục tiêu. Với luồng ASIC băng tape-out thực thụ (OpenLane/LibreLane), các cell cô lập nguồn `lpflow_*` thường bị đưa vào `dont_use` nếu không thiết kế miền nguồn rời.
3. **Vì sao diện tích không so thẳng:** `401.635 µm²` là tổng diện tích hình học của riêng 66 standard cell trước Place & Route (density thực tế thường chỉ đạt 40–60%, chưa kể welltap/decap/filler và hành lang định tuyến), còn `5350.350 µm²` (`4684.400 µm²` core) của `top_alu4` là toàn bộ diện tích chip hoàn chỉnh sau định tuyến `metal1..metal4`, lưới `VDD`/`GND` và 18 pin ngoại vi.

## 3. Bảng kê chi tiết 26 loại standard cell trong `alu4_synth_sky130.v`
- Nguồn diện tích: `/foss/pdks/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib` (đối chiếu tổng `stat -liberty` của Yosys = `401.635200` µm²).
- Nguồn đếm transistor: `/foss/pdks/sky130A/libs.ref/sky130_fd_sc_hd/spice/sky130_fd_sc_hd.spice` (đối chiếu khớp 100% với `/foss/pdks/sky130A/libs.ref/sky130_fd_sc_hd/cdl/sky130_fd_sc_hd.cdl`).

| STT | Loại cell (`sky130_fd_sc_hd__*`) | Số lượng | Diện tích/cell (µm²) | Tổng diện tích (µm²) | NMOS/cell | PMOS/cell | MOSFET/cell | Tổng MOSFET | Khớp `.spice` & `.cdl` |
|---|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | `a21oi_1` | 2 | 5.0048 | 10.0096 | 3 | 3 | 6 | 12 | Khớp |
| 2 | `a221oi_1` | 1 | 8.7584 | 8.7584 | 5 | 5 | 10 | 10 | Khớp |
| 3 | `a22oi_1` | 2 | 7.5072 | 15.0144 | 4 | 4 | 8 | 16 | Khớp |
| 4 | `a32oi_1` | 1 | 8.7584 | 8.7584 | 5 | 5 | 10 | 10 | Khớp |
| 5 | `and3_1` | 4 | 6.2560 | 25.0240 | 4 | 4 | 8 | 32 | Khớp |
| 6 | `clkinv_1` | 2 | 3.7536 | 7.5072 | 1 | 2 | 3 | 6 | Khớp |
| 7 | `lpflow_inputiso1p_1` | 1 | 6.2560 | 6.2560 | 3 | 3 | 6 | 6 | Khớp |
| 8 | `lpflow_isobufsrc_1` | 4 | 6.2560 | 25.0240 | 3 | 3 | 6 | 24 | Khớp |
| 9 | `maj3_1` | 2 | 10.0096 | 20.0192 | 7 | 7 | 14 | 28 | Khớp |
| 10 | `nand2_1` | 7 | 3.7536 | 26.2752 | 2 | 2 | 4 | 28 | Khớp |
| 11 | `nand2b_1` | 1 | 6.2560 | 6.2560 | 3 | 3 | 6 | 6 | Khớp |
| 12 | `nand3_1` | 3 | 5.0048 | 15.0144 | 3 | 3 | 6 | 18 | Khớp |
| 13 | `nand3b_1` | 1 | 7.5072 | 7.5072 | 4 | 4 | 8 | 8 | Khớp |
| 14 | `nor2_1` | 9 | 3.7536 | 33.7824 | 2 | 2 | 4 | 36 | Khớp |
| 15 | `nor3_1` | 2 | 5.0048 | 10.0096 | 3 | 3 | 6 | 12 | Khớp |
| 16 | `nor4_1` | 1 | 6.2560 | 6.2560 | 4 | 4 | 8 | 8 | Khớp |
| 17 | `o2111ai_1` | 1 | 8.7584 | 8.7584 | 5 | 5 | 10 | 10 | Khớp |
| 18 | `o211ai_1` | 2 | 7.5072 | 15.0144 | 4 | 4 | 8 | 16 | Khớp |
| 19 | `o21ai_0` | 5 | 5.0048 | 25.0240 | 3 | 3 | 6 | 30 | Khớp |
| 20 | `o22ai_1` | 2 | 6.2560 | 12.5120 | 4 | 4 | 8 | 16 | Khớp |
| 21 | `o2bb2ai_1` | 1 | 8.7584 | 8.7584 | 5 | 5 | 10 | 10 | Khớp |
| 22 | `o31a_1` | 1 | 8.7584 | 8.7584 | 5 | 5 | 10 | 10 | Khớp |
| 23 | `or3_1` | 1 | 6.2560 | 6.2560 | 4 | 4 | 8 | 8 | Khớp |
| 24 | `or3b_1` | 1 | 8.7584 | 8.7584 | 5 | 5 | 10 | 10 | Khớp |
| 25 | `or4_1` | 2 | 7.5072 | 15.0144 | 5 | 5 | 10 | 20 | Khớp |
| 26 | `xnor2_1` | 7 | 8.7584 | 61.3088 | 5 | 5 | 10 | 70 | Khớp |
| **Tổng** | **26 loại cell** | **66** | — | **401.635200** | — | — | — | **460** (229N+231P) | **26/26 khớp** |
