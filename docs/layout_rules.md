# docs/layout_rules.md – QUY TẮC THIẾT KẾ LAYOUT SKY130 & CHUẨN HÓA HÌNH HỌC CELL

Dự án: **4-Bit ALU (`top_alu4`) – SkyWater 130nm (`sky130A`, 1.8 V)**  
Tài liệu được khóa theo Task Card **T30** (`pass-T25 12a35cb6d3da1c87b90abf54574b5bf556f31113`).  
Mọi giá trị trong tài liệu được trích xuất trực tiếp từ PDK thật bên trong Docker container:  
`/foss/pdks/sky130A/libs.tech/magic/sky130A.tech` và `/foss/pdks/sky130A/libs.tech/magic/sky130A.magicrc` (bằng chứng thực nghiệm: [`logs/T30_tech_extract.log`](file:///home/hanyuihanawa/VLSI/alu4/logs/T30_tech_extract.log)).

---

## 1. Nguồn PDK & Đơn vị lưới (Grid & Scaling)

### 1.1 Thông tin công nghệ & Magic Techfile
- **PDK**: `SkyWater SKY130` (phiên bản `sky130A`, open-source).
- **Môi trường thực thi**: Docker image `hpretl/iic-osic-tools@sha256:2a37a0e0ed9ed562448e574ec3d5380b4803538f36ba025fc75cc1f9cf937c85`.
- **Đường dẫn techfile**: `/foss/pdks/sky130A/libs.tech/magic/sky130A.tech` (6230 dòng, tech format 35, version 1.0.575-2-g7b70722).
- **File khởi tạo Magic**: `/foss/pdks/sky130A/libs.tech/magic/sky130A.magicrc`.

### 1.2 Đơn vị lưới & Độ phân giải (Grid Resolution)
Theo cấu hình trong `sky130A.magicrc` (dòng 6–10) và `sky130A.tech` (dòng 698–703):
- **Lambda cơ sở**: `set scalefac [tech lambda]` $\to 1\ \lambda = 0.010\ \mu\text{m} = 10\text{ nm}$.
- **Hệ số chia lưới (Scalegrid)**: `scalegrid 1 2` được kích hoạt tự động:
  $$\text{1 đơn vị nội bộ Magic (internal unit)} = \frac{1}{2}\ \lambda = 0.005\ \mu\text{m} = 5\text{ nm}$$
- **GDSII Scalefactor**: `scalefactor 10 nanometers`, `gridlimit 5`.
- **Nguyên tắc tọa độ bắt buộc**:
  - Mọi tọa độ hình học ($X, Y$), chiều rộng ($W$), chiều dài ($L$), khoảng cách (spacing) và phần nhô (overhang) đều phải là **bội số nguyên của $0.005\ \mu\text{m}$ (5 nm)**.
  - Tuyệt đối không đặt đỉnh (vertex) hoặc cạnh (edge) lệch khỏi lưới 5 nm để tránh lỗi `offgrid` khi xuất GDSII.

### 1.3 Quy tắc góc hình học (Angle Constraints)
Căn cứ `sky130A.tech`:
- **Góc 90° bắt buộc (nghiêm cấm mọi góc chéo 45°/bất kỳ)**:
  - Lớp Poly: dòng 4380: `angles allpoly,polyfill 90` *(x.2)*
  - Lớp Local Interconnect (`li1`): dòng 4584: `angles *locali,rli 90` *(x.2)*
  - Lớp Diffusion / Active / Tap: `angles allactive 90`
- **Góc 45° và 90° được phép**:
  - Lớp Metal1: dòng 4610: `angles allm1,m1fill 45` *(x.3a)*
  - Lớp Metal2: dòng 4648: `angles allm2 45` *(x.3a)*
  - Lớp Metal3: dòng 4686: `angles allm3 45` *(x.3a)*
- **Khuyến nghị thiết kế cho dự án ALU**: Giữ toàn bộ layout ở **góc vuông 90° (Manhattan geometry)** trên mọi lớp để đảm bảo mật độ đóng gói cao nhất và tránh lỗi DRC góc nhỏ.

---

## 2. Bảng Quy tắc DRC cốt lõi (Core DRC Rules)

Bảng số liệu tổng hợp được đối chiếu trực tiếp giữa `sky130A.tech` và tài liệu chính thức [SkyWater SKY130 Periphery Rules](https://skywater-pdk.readthedocs.io/en/main/rules/periphery.html):

| Nhóm lớp | Mã quy tắc | Tên lớp Magic | Mô tả quy tắc kỹ thuật | Dòng trong `sky130A.tech` | Giá trị tối thiểu ($\mu\text{m}$) | Giá trị (nm / grid) |
|---|---|---|---|---|---|---|
| **NWELL** | `nwell.1` | `nwell`, `allnwell` | Chiều rộng tối thiểu của N-well | 4195 | $\ge 0.840\ \mu\text{m}$ | 840 nm (168 grid) |
| | `nwell.2a` | `allnwell` | Khoảng cách tối thiểu giữa 2 N-well khác điện thế | 4196 | $\ge 1.270\ \mu\text{m}$ | 1270 nm (254 grid) |
| **DIFF/TAP** | `diff/tap.1` | `ndiff`, `pdiff`, `psd`, `nsd` | Chiều rộng tối thiểu diffusion & tap | 4216 | $\ge 0.150\ \mu\text{m}$ | 150 nm (30 grid) |
| | `diff/tap.3` | `alldifflv` | Khoảng cách giữa diffusion với diffusion | 4228 | $\ge 0.270\ \mu\text{m}$ | 270 nm (54 grid) |
| | `diff/tap.9` | `*ndiff`, `nfet` $\leftrightarrow$ `allnwell` | Khoảng cách từ N-diffusion đến N-well | 4242 | $\ge 0.340\ \mu\text{m}$ | 340 nm (68 grid) |
| | `diff/tap.11`| `*psd` (ptap) $\leftrightarrow$ `allnwell` | Khoảng cách từ P-tap đến N-well | 4247 | $\ge 0.130\ \mu\text{m}$ | 130 nm (26 grid) |
| | `diff/tap.8` | `*pdiff`, `pfet` bên trong `allnwell` | N-well bao quanh (enclosure) P-diffusion/PMOS | 4254 | $\ge 0.180\ \mu\text{m}$ | 180 nm (36 grid) |
| | `diff/tap.10`| `*nsd` (ntap) bên trong `allnwell` | N-well bao quanh (enclosure) N-tap | 4250 | $\ge 0.180\ \mu\text{m}$ | 180 nm (36 grid) |
| **LATCHUP** | `LU.2` | `*ndiff` $\leftrightarrow$ `*psd` (ptap) | Khoảng cách tối đa từ N-diff đến P-tap | 4321 | $\le 15.000\ \mu\text{m}$ | 15000 nm |
| | `LU.3` | `*pdiff` $\leftrightarrow$ `*nsd` (ntap) | Khoảng cách tối đa từ P-diff đến N-tap | 4325 | $\le 15.000\ \mu\text{m}$ | 15000 nm |
| **POLY** | `poly.1a` | `allpoly`, `poly` | Chiều rộng poly tối thiểu (chiều dài kênh $L$) | 4333 | $\ge 0.150\ \mu\text{m}$ | 150 nm (30 grid) |
| | `poly.2` | `allpoly` $\leftrightarrow$ `allpoly` | Khoảng cách tối thiểu giữa 2 đường poly | 4334 | $\ge 0.210\ \mu\text{m}$ | 210 nm (42 grid) |
| | `poly.4` | `allpolynonfet` $\leftrightarrow$ `diff` | Khoảng cách từ poly không phải gate tới diff | 4339 | $\ge 0.075\ \mu\text{m}$ | 75 nm (15 grid) |
| | `poly.7` | `*ndiff`, `*pdiff` | Diffusion nhô ra khỏi kênh gate (overhang) | 4342, 4345 | $\ge 0.250\ \mu\text{m}$ | 250 nm (50 grid) |
| | `poly.8` | `*poly` | Poly nhô ra khỏi kênh gate (gate overhang) | 4347 | $\ge 0.130\ \mu\text{m}$ | 130 nm (26 grid) |
| **LICON** | `licon.1` | `ndc`, `pdc`, `nsc`, `psc`, `pc` | Kích thước lỗ tiếp xúc contact (cố định) | 4442–4448 | $= 0.170\ \mu\text{m}$ | 170 nm (34 grid) |
| | `licon.2` | contact $\leftrightarrow$ contact | Khoảng cách tối thiểu giữa 2 contact | 4461–4467 | $\ge 0.170\ \mu\text{m}$ | 170 nm (34 grid) |
| | `licon.14` | `pc` (poly contact) $\leftrightarrow$ `diff` | Khoảng cách từ poly contact tới diffusion | 4469 | $\ge 0.190\ \mu\text{m}$ | 190 nm (38 grid) |
| | `licon.11` | `ndc`, `pdc` $\leftrightarrow$ gate | Khoảng cách từ diffusion contact tới gate | 4476 | $\ge 0.050\ \mu\text{m}$ | 50 nm (10 grid) |
| | `licon.5a` | diff bao quanh `ndc`, `pdc` | Diffusion bao quanh contact (mọi hướng) | 4489, 4491 | $\ge 0.040\ \mu\text{m}$ | 40 nm (8 grid) |
| | `licon.5c` | diff bao quanh `ndc`, `pdc` | Diffusion bao quanh contact theo ít nhất 1 hướng | 4504, 4506 | $\ge 0.060\ \mu\text{m}$ | 60 nm (12 grid) |
| | `licon.7` | tap bao quanh `nsc`, `psc` | Tap bao quanh tap contact theo ít nhất 1 hướng | 4514, 4516 | $\ge 0.120\ \mu\text{m}$ | 120 nm (24 grid) |
| | `licon.8` | poly bao quanh `pc` | Poly bao quanh poly contact (mọi hướng) | 4547 | $\ge 0.050\ \mu\text{m}$ | 50 nm (10 grid) |
| | `licon.8a` | poly bao quanh `pc` | Poly bao quanh poly contact theo ít nhất 1 hướng | 4549 | $\ge 0.080\ \mu\text{m}$ | 80 nm (16 grid) |
| **LI1** | `li.1` | `*li`, `locali` | Chiều rộng tối thiểu lớp kim loại cục bộ li1 | 4560 | $\ge 0.170\ \mu\text{m}$ | 170 nm (34 grid) |
| | `li.3` | `*locali` $\leftrightarrow$ `*locali` | Khoảng cách tối thiểu giữa 2 đường li1 | 4563 | $\ge 0.170\ \mu\text{m}$ | 170 nm (34 grid) |
| | `li.5` | `locali` bao quanh contact | Li1 bao quanh contact theo ít nhất 1 hướng | 4575, 4578 | $\ge 0.080\ \mu\text{m}$ | 80 nm (16 grid) |
| | `li.6` | `allli` | Diện tích tối thiểu của một mảng li1 | 4582 | $\ge 0.0561\ \mu\text{m}^2$| 56100 nm² |
| **MCON** | `mcon.1` | `mcon` (li1 $\leftrightarrow$ met1) | Kích thước lỗ tiếp xúc mcon (cố định) | 4592 | $= 0.170\ \mu\text{m}$ | 170 nm (34 grid) |
| | `mcon.2` | `mcon` $\leftrightarrow$ `mcon` | Khoảng cách tối thiểu giữa 2 mcon | 4593 | $\ge 0.190\ \mu\text{m}$ | 190 nm (38 grid) |
| **METAL1** | `met1.1` | `*m1`, `metal1` | Chiều rộng tối thiểu kim loại metal1 | 4601 | $\ge 0.140\ \mu\text{m}$ | 140 nm (28 grid) |
| | `met1.2` | `allm1` $\leftrightarrow$ `allm1` | Khoảng cách tối thiểu giữa 2 đường metal1 | 4602 | $\ge 0.140\ \mu\text{m}$ | 140 nm (28 grid) |
| | `met1.4` | `metal1` bao quanh `mcon` | Metal1 bao quanh mcon (mọi hướng) | 4605 | $\ge 0.030\ \mu\text{m}$ | 30 nm (6 grid) |
| | `met1.5` | `metal1` bao quanh `mcon` | Metal1 bao quanh mcon theo ít nhất 1 hướng | 4607 | $\ge 0.060\ \mu\text{m}$ | 60 nm (12 grid) |
| | `met1.6` | `allm1` | Diện tích tối thiểu của một mảng metal1 | 4603 | $\ge 0.0830\ \mu\text{m}^2$| 83000 nm² |
| **VIA1** | `via.1a` | `via1`, `v1` | Kích thước Via1 trong Magic | 4630 | $= 0.260\ \mu\text{m}$ | 260 nm (52 grid) |
| | `via.2` | `via1` $\leftrightarrow$ `via1` | Khoảng cách tối thiểu giữa 2 via1 | 4631 | $\ge 0.060\ \mu\text{m}$ | 60 nm (12 grid) |
| **METAL2** | `met2.1` | `allm2`, `metal2` | Chiều rộng tối thiểu kim loại metal2 | 4644 | $\ge 0.140\ \mu\text{m}$ | 140 nm (28 grid) |
| | `met2.2` | `allm2` $\leftrightarrow$ `allm2` | Khoảng cách tối thiểu giữa 2 đường metal2 | 4645 | $\ge 0.140\ \mu\text{m}$ | 140 nm (28 grid) |
| | `met2.6` | `allm2` | Diện tích tối thiểu của một mảng metal2 | 4646 | $\ge 0.0676\ \mu\text{m}^2$| 67600 nm² |
| **VIA2** | `via2.1a`| `via2`, `v2` | Kích thước Via2 trong Magic | 4668 | $= 0.280\ \mu\text{m}$ | 280 nm (56 grid) |
| | `via2.2` | `via2` $\leftrightarrow$ `via2` | Khoảng cách tối thiểu giữa 2 via2 | 4670 | $\ge 0.120\ \mu\text{m}$ | 120 nm (24 grid) |
| **METAL3** | `met3.1` | `allm3`, `metal3` | Chiều rộng tối thiểu kim loại metal3 | 4682 | $\ge 0.300\ \mu\text{m}$ | 300 nm (60 grid) |
| | `met3.2` | `allm3` $\leftrightarrow$ `allm3` | Khoảng cách tối thiểu giữa 2 đường metal3 | 4683 | $\ge 0.300\ \mu\text{m}$ | 300 nm (60 grid) |
| | `met3.6` | `allm3` | Diện tích tối thiểu của một mảng metal3 | 4684 | $\ge 0.2400\ \mu\text{m}^2$| 240000 nm² |
| **VIA3** | `via3.1` | `via3`, `v3` | Kích thước Via3 trong Magic (`v3/m3`) | 4702 | $= 0.320\ \mu\text{m}$ | 320 nm (64 grid) |
| | `via3.2` | `via3` $\leftrightarrow$ `via3` | Khoảng cách tối thiểu giữa 2 via3 | 4703 | $\ge 0.080\ \mu\text{m}$ | 80 nm (16 grid) |
| | `via3.5` | `metal3` bao quanh `via3` | Metal3 bao quanh via3 (theo 1 hướng) | 4704 | $\ge 0.030\ \mu\text{m}$ | 30 nm (6 grid) |
| | `met4.3` | `metal4` bao quanh `via3` | Metal4 bao quanh via3 | 4706 | $\ge 0.005\ \mu\text{m}$ | 5 nm (1 grid) |
| **METAL4** | `met4.1` | `allm4`, `metal4` | Chiều rộng tối thiểu kim loại metal4 | 4717 | $\ge 0.300\ \mu\text{m}$ | 300 nm (60 grid) |
| | `met4.2` | `allm4` $\leftrightarrow$ `allm4` | Khoảng cách tối thiểu giữa 2 đường metal4 | 4718 | $\ge 0.300\ \mu\text{m}$ | 300 nm (60 grid) |
| | `met4.4a`| `allm4` | Diện tích tối thiểu của một mảng metal4 | 4719 | $\ge 0.2400\ \mu\text{m}^2$| 240000 nm² |
| | `met4.5b`| `allm4 > 3um` $\leftrightarrow$ `allm4` | Khoảng cách với bản rộng `metal4 > 3.005 µm` | 4725 | $\ge 0.400\ \mu\text{m}$ | 400 nm (80 grid) |

---

## 3. Chuẩn hình học Standard Cell & Floorplan Pitch-Matching

### 3.1 Khóa chiều cao chuẩn $H_{cell} = 3.60\ \mu\text{m}$
Nhằm phục vụ việc ghép nối (abutment) các leaf cell (`cell_inv`, `cell_nand2`, `cell_nor2`, `cell_xor2`, `cell_mux2`, `cell_fa`) thành `slice_alu1b` và `top_alu4` mà không cần chèn cell trung gian (filler / tap cell phức tạp), toàn bộ cell trong dự án thống nhất dùng chung **chiều cao chuẩn cố định**:
$$H_{cell} = 3.600\ \mu\text{m} = 360\ \lambda = 720\text{ grid units (5 nm)}$$

### 3.2 Bảng tọa độ trục Y khóa cứng cho Standard Cell
Gốc tọa độ $(0, 0)$ đặt tại **góc dưới-trái (bottom-left)** của cell:

| Vùng chức năng | Lớp Magic chính | Tọa độ $Y_{min}\ (\mu\text{m})$ | Tọa độ $Y_{max}\ (\mu\text{m})$ | Chiều cao $\Delta Y\ (\mu\text{m})$ | Ghi chú thiết kế |
|---|---|---|---|---|---|
| **Ray nguồn GND** | `metal1` | $0.000$ | $0.480$ | $0.480$ | Chạy ngang suốt cell từ $X=0$ đến $X=W_{cell}$ |
| **Substrate Tap (P-tap)**| `ptap` / `psc` | $0.100$ | $0.380$ | $0.280$ | Đặt dưới ray GND; tiếp xúc `psc` $0.17 \times 0.17$ tại $Y=[0.155, 0.325]$ |
| *Khoảng cách P-tap $\leftrightarrow$ NMOS* | *(khoảng hở)* | $0.380$ | $0.650$ | $0.270$ | Đạt đúng chuẩn `diff/tap.3` ($\ge 0.270\ \mu\text{m}$) |
| **Vùng chủ động NMOS** | `ndiff` / `nfet` | $0.650$ | $1.070$ | **$0.420$** | Đúng $W_n = 0.42\ \mu\text{m}$ theo DECISIONS.md §C |
| *Gate Poly NMOS* | `poly` | $0.520$ | $1.200$ | $0.680$ | $L=0.15\ \mu\text{m}$, nhô ra 2 đầu $0.130\ \mu\text{m}$ đạt `poly.8` |
| *Khoảng cách Poly NMOS $\leftrightarrow$ P-tap*| *(khoảng hở)* | $0.380$ | $0.520$ | $0.140$ | Đạt chuẩn `poly.4` ($\ge 0.075\ \mu\text{m}$) |
| *Khoảng cách NMOS $\leftrightarrow$ N-well* | *(khoảng hở)* | $1.070$ | $1.450$ | $0.380$ | Đạt chuẩn `diff/tap.9` ($\ge 0.340\ \mu\text{m}$) |
| **Biên dưới N-well** | `nwell` | $1.450$ | $3.600$ | $2.150$ | N-well phủ kín nửa trên của cell, rộng suốt chiều $X$ |
| *Khoảng cách N-well $\leftrightarrow$ PMOS* | `nwell` bao quanh | $1.450$ | $1.700$ | $0.250$ | Đạt chuẩn `diff/tap.8` ($\ge 0.180\ \mu\text{m}$) |
| **Vùng chủ động PMOS** | `pdiff` / `pfet` | $1.700$ | $2.540$ | **$0.840$** | Đúng $W_p = 0.84\ \mu\text{m}$ theo DECISIONS.md §C |
| *Gate Poly PMOS* | `poly` | $1.570$ | $2.670$ | $1.100$ | $L=0.15\ \mu\text{m}$, nhô ra 2 đầu $0.130\ \mu\text{m}$ đạt `poly.8` |
| *Khoảng cách NMOS $\leftrightarrow$ PMOS* | *(kênh routing)* | $1.070$ | $1.700$ | $0.630$ | Đạt `diff/tap.3` ($\ge 0.270$); nếu poly tách rời đạt `poly.2` ($0.370 \ge 0.210$) |
| *Khoảng cách PMOS $\leftrightarrow$ N-tap* | *(khoảng hở)* | $2.540$ | $2.900$ | $0.360$ | Đạt đúng chuẩn `diff/tap.3` ($\ge 0.270\ \mu\text{m}$) |
| **Well Tap (N-tap)** | `ntap` / `nsc` | $2.900$ | $3.180$ | $0.280$ | Tiếp xúc `nsc` $0.17 \times 0.17$ tại $Y=[2.955, 3.125]$ |
| *Khoảng cách N-tap $\leftrightarrow$ đỉnh N-well*| `nwell` bao quanh | $3.180$ | $3.600$ | $0.420$ | Đạt chuẩn `diff/tap.10` ($\ge 0.180\ \mu\text{m}$) |
| **Ray nguồn VDD** | `metal1` | $3.120$ | $3.600$ | $0.480$ | Chạy ngang suốt cell từ $X=0$ đến $X=W_{cell}$ |

### 3.3 Phép cộng hình học chứng minh không vi phạm DRC
Chứng minh tính tương thích hình học từ đáy lên đỉnh:
$$Y_0 = 0.000\ \mu\text{m}\quad (\text{đáy GND})$$
$$Y_1 = 0.380\ \mu\text{m}\quad (\text{đỉnh ptap, nằm gọn dưới ray GND } 0.480\ \mu\text{m})$$
$$Y_2 = 0.380 + 0.270\ (\text{diff/tap.3}) = 0.650\ \mu\text{m}\quad (\text{đáy NMOS})$$
$$Y_3 = 0.650 + 0.420\ (W_n) = 1.070\ \mu\text{m}\quad (\text{đỉnh NMOS})$$
$$Y_4 = 1.070 + 0.380\ (\ge 0.340\ \text{diff/tap.9}) = 1.450\ \mu\text{m}\quad (\text{đáy N-well})$$
$$Y_5 = 1.450 + 0.250\ (\ge 0.180\ \text{diff/tap.8}) = 1.700\ \mu\text{m}\quad (\text{đáy PMOS})$$
$$Y_6 = 1.700 + 0.840\ (W_p) = 2.540\ \mu\text{m}\quad (\text{đỉnh PMOS})$$
$$Y_7 = 2.540 + 0.360\ (\ge 0.270\ \text{diff/tap.3}) = 2.900\ \mu\text{m}\quad (\text{đáy N-tap})$$
$$Y_8 = 2.900 + 0.280\ (\text{chiều cao N-tap}) = 3.180\ \mu\text{m}\quad (\text{đỉnh N-tap})$$
$$Y_9 = 3.180 + 0.420\ (\ge 0.180\ \text{diff/tap.10}) = 3.600\ \mu\text{m}\quad (\text{đỉnh N-well \& đỉnh VDD})$$
$$\implies \mathbf{H_{cell} = 3.600\ \mu\text{m}}$$
Bằng chứng thực nghiệm: bài kiểm tra hình học với cấu trúc này trong Magic 8.3 chạy `drc style drc(full)` xác nhận **Total DRC errors found: 0** ([`logs/T30_tech_extract.log`](file:///home/hanyuihanawa/VLSI/alu4/logs/T30_tech_extract.log)).

### 3.4 Phân tầng kim loại (Metal Layer Hierarchy)
Để tối ưu hóa diện tích và tránh nghẽn mạch (congestion) khi đi dây:
1. **`li1` (Local Interconnect)**:
   - Dùng nội bộ trong leaf cell: nối giữa cực D/S của NMOS, PMOS và cổng poly; tiếp xúc contact `ndc`, `pdc`, `pc`, `nsc`, `psc` và dẫn lên `mcon`.
   - Lưu ý `li.5`: `locali` phải nhô ra quá mép contact $\ge 0.080\ \mu\text{m}$ theo ít nhất 1 phương.
2. **`met1` (Metal1)**:
   - Chiều ưu tiên: **Ngang (Horizontal)**.
   - Làm 2 ray nguồn liên tục: `GND` ($Y = [0.00, 0.48]\ \mu\text{m}$) và `VDD` ($Y = [3.12, 3.60]\ \mu\text{m}$).
   - Đặt các pin I/O của leaf cell (ví dụ chân `A`, `B`, `Y`, `S`, `SB`) và các cầu nối ngang ngắn trong cell.
3. **`met2` (Metal2)**:
   - Chiều ưu tiên: **Dọc (Vertical)**.
   - Dùng đi dây liên kết giữa các leaf cell bên trong `slice_alu1b` (tầng T37).
4. **`met3` (Metal3)**:
   - Chiều ưu tiên: **Ngang** bên trong `cell_fa`, hoặc **Dọc** trong các hành lang kết nối giữa các hàng của `slice_alu1b` (trực giao với `met2` hành lang).
5. **`met4` (Metal4)**:
   - Chiều ưu tiên: **Dọc (Vertical)**.
   - Dùng ở `slice_alu1b` (T37) để nối cầu vượt qua các đường `met3` ngang của `cell_fa` (`Xfa/A`, `Xfa/Sum`), và làm bus trục dọc cho các chân chọn chung $S[2:0], S0B..S2B$ ở `top_alu4` (T38).

---

## 4. Quy ước Pin/Port & Body Tap cho LVS

### 4.1 Quy ước tên chân (Port Naming)
Nhãn port trên layout bắt buộc phải **trùng khớp 100% từng ký tự và kiểu chữ (case-sensitive)** với netlist LVS xuất từ schematic (`verification/lvs/<cell>_sch.spice`):
- Nguồn & Đất: `VDD`, `GND`
- Inverter (`cell_inv`): `A`, `Y`, `VDD`, `GND`
- Cổng 2 ngõ vào (`cell_nand2`, `cell_nor2`, `cell_xor2`): `A`, `B`, `Y`, `VDD`, `GND`
- Bộ chọn (`cell_mux2`): `D0`, `D1`, `S`, `SB`, `Y`, `VDD`, `GND`
- Bộ cộng toàn phần (`cell_fa`): `A`, `B`, `Cin`, `Sum`, `Cout`, `VDD`, `GND`
- Bit-slice (`slice_alu1b`): `A`, `B`, `Cin`, `A_prev`, `A_next`, `S0`, `S1`, `S2`, `S0B`, `S1B`, `S2B`, `Result`, `Cout`, `VDD`, `GND`
- ALU 4-bit (`top_alu4`): `A0..A3`, `B0..B3`, `S0..S2`, `Result0..Result3`, `Cout`, `VDD`, `GND`

### 4.2 Lệnh gán nhãn & thuộc tính Port trong Magic
Nhãn port phải được gắn trên lớp kim loại dẫn điện (`metal1` hoặc `locali`), sử dụng lệnh Tcl trong Magic:
```tcl
# Ví dụ tạo Port VDD trên metal1
box 0.00um 3.12um 0.48um 3.60um
label VDD FreeSans 250 0 0 0 metal1
port make
port class power
port use power

# Ví dụ tạo Port GND trên metal1
box 0.00um 0.00um 0.48um 0.48um
label GND FreeSans 250 0 0 0 metal1
port make
port class ground
port use ground

# Ví dụ tạo ngõ vào A trên metal1
box 0.50um 1.50um 0.70um 1.70um
label A FreeSans 250 0 0 0 metal1
port make
port class default
port use signal
port direction input

# Ví dụ tạo ngõ ra Y trên metal1
box 1.20um 1.50um 1.40um 1.70um
label Y FreeSans 250 0 0 0 metal1
port make
port class default
port use signal
port direction output
```

### 4.3 Quy tắc bắt buộc về Body Tap trong từng Leaf Cell
Nhằm đảm bảo mỗi leaf cell (`cell_inv`, `cell_nand2`, v.v.) có thể chạy LVS độc lập và **PASS 100% ngay từ cấp cell con** trước khi ghép lên slice:
1. **Mọi leaf cell bắt buộc phải tích hợp ít nhất 1 P-tap (`ptap`/`psc`) nối xuống `GND`**.
2. **Mọi leaf cell bắt buộc phải tích hợp ít nhất 1 N-tap (`ntap`/`nsc`) nối lên `VDD`**.
3. Không thiết kế cell "tap-less" (thiếu tap) vì sẽ gây lỗi body hở (floating substrate/well) khi so sánh LVS độc lập với Netgen.

---

## 5. Quy trình kiểm tra DRC & LVS Batch tự động

Toàn bộ quy trình xác minh DRC và LVS được tự động hóa qua script `scripts/run_drc_lvs.sh` chạy bên trong container Docker:

```mermaid
flowchart TD
    A["layout/*.mag"] --> B["Magic batch: DRC Full"]
    B --> C{"DRC count == 0?"}
    C -- "Lỗi > 0" --> D["Ghi verification/drc/<cell>_drc.rpt & FAIL"]
    C -- "DRC = 0" --> E["Magic batch: ext2spice lvs"]
    E --> F["Xuất verification/lvs/<cell>_lay.spice"]
    F --> G["Netgen batch: LVS với sky130A_setup.tcl"]
    H["verification/lvs/<cell>_sch.spice"] --> G
    G --> I{"Netgen reports:<br/>Circuits match uniquely?"}
    I -- "Mismatch" --> J["Ghi verification/lvs/<cell>_lvs.rpt & FAIL"]
    I -- "Match" --> K["Ghi verification/lvs/<cell>_lvs.rpt & PASS (Exit 0)"]
```

### 5.1 Chuỗi lệnh Magic DRC & Netlist Extraction
```bash
magic -dnull -noconsole -rcfile "$PDKPATH/libs.tech/magic/sky130A.magicrc" << EOF
load layout/cell/<cell_name>.mag
select top cell
box

# 1. Kiểm tra DRC
drc style drc(full)
drc check
drc catchup
set drc_err [drc count total]
puts "TOTAL_DRC_ERRORS: \$drc_err"
if {\$drc_err > 0} {
    puts "DRC_VIOLATIONS:"
    drc why
}

# 2. Trích xuất Layout SPICE phục vụ LVS
extract all
ext2spice lvs
ext2spice -o verification/lvs/<cell_name>_lay.spice
quit -noprompt
EOF
```

### 5.2 Chuỗi lệnh Netgen LVS Batch
```bash
netgen -batch lvs \
  "verification/lvs/<cell_name>_lay.spice <cell_name>" \
  "verification/lvs/<cell_name>_sch.spice <cell_name>" \
  "$PDKPATH/libs.tech/netgen/sky130A_setup.tcl" \
  verification/lvs/<cell_name>_lvs.rpt
```

### 5.3 Tiêu chí PASS nghiêm ngặt
- DRC: Tổng số lỗi trong `verification/drc/<cell_name>_drc.rpt` **phải đúng bằng 0**.
- LVS: Báo cáo `verification/lvs/<cell_name>_lvs.rpt` **phải chứa chuỗi `Circuits match uniquely.`**, số lượng linh kiện (MOSFET, transistor counts) và số cổng I/O phải khớp 100% giữa layout và schematic.
