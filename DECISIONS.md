# DECISIONS.md – SPEC ĐÃ CHỐT (chỉ sửa khi người dùng xác nhận)

## A. Đã chốt
- ALU 4 bit: A[3:0], B[3:0], Result[3:0], Cout. Tổng ĐÚNG 8 chức năng (SHL/SHR nằm trong 8).
- Opcode 3 bit S[2:0], dùng hết 8 mã:

| S2 S1 S0 | Phép | Biểu thức |
|---|---|---|
| 000 | ADD | A + B |
| 001 | SUB | A + ~B + 1 |
| 010 | AND | A · B |
| 011 | OR  | A + B (logic OR) |
| 100 | XOR | A ⊕ B |
| 101 | NOT | ~A (không dùng B) |
| 110 | SHL | {A[2:0], 0} |
| 111 | SHR | {0, A[3:1]} |

- Công nghệ/luồng: SKY130 (sky130A), VDD = 1.8 V; Xschem → Ngspice → Magic → Netgen.
- Cách chia sẻ bộ cộng cho SUB: bộ cộng nhận B' = B XOR S0 và Cin = S0; chỉ ngõ ra bộ cộng được MUX chọn khi S2S1 = 00. AND/OR/XOR dùng B gốc.
- Phép dịch chỉ là đi dây tới ngõ vào MUX (bit biên nối GND), không thêm cổng.
- Thiết kế phân cấp bit-slice; DRC/LVS khối con sạch trước khi ghép.
- Môi trường thực thi: Docker image hpretl/iic-osic-tools (khoá theo image ID, 
  không pull/update); PDK dùng sky130A trong container (/foss/pdks/sky130A); 
  không dùng PDK ciel trên host.


## B. Đã chốt (người dùng xác nhận, ủy quyền cho Claude đề xuất) [2026-11-28]
- Cout = 0 với mọi phép không phải ADD/SUB.
- SUB: Cout = carry-out của A + ~B + 1 (Cout = 1 nghĩa là không mượn, A ≥ B).
- ALU không có ngõ vào Cin ngoài; Cin của bộ cộng là nội bộ (= S0).
- Corner chính: tt. Corner ss, ff thuộc phần nâng cao.

## C. Tham số đã chốt [2026-11-28] (có thể chỉnh sau T24, phải ghi vào mục D)
- Tụ tải: CL = 10 fF tại Result[3:0] và Cout.
- Xung vào: tr = tf = 100 ps. Mạch tổ hợp, không có clock.
- Kiểm chức năng: giữ mỗi vector 20 ns, so sánh ngõ ra ở cuối khoảng giữ.
- Kiểu MUX: mux2 bằng transmission gate, ghép cây thành 8:1, buffer 2 inverter ở 
  ngõ ra mỗi bit. Inverter tạo S đảo dùng chung ở mức top. 
  Dự phòng nếu layout/LVS TG quá khó: MUX bằng CMOS tĩnh (NAND/NOR/INV).
- Kích thước ban đầu: L = 0.15 µm; Wn = 0.42 µm; Wp = 0.84 µm. 
  Gemini phải tra tài liệu SKY130 xác nhận W/L tối thiểu của nfet_01v8/pfet_01v8 
  trước khi dùng; tinh chỉnh bằng mô phỏng.
- Đo delay: ngưỡng 50% VDD (0.9 V), có CL.
- Critical path (carry lan bit 0→3): chế độ ADD, giữ A = 1111, đổi B từ 0000 
  sang 0001; kỳ vọng Result = 0000 và Cout = 1. Gemini phải xác nhận lại bằng waveform.
- Nâng cao, theo thứ tự ưu tiên: (1) power + PDP, (2) corner ss/ff, 
  (3) PEX post-layout so với pre-layout, (4) quét CL 10/20/50 fF nếu dư thời gian.
  Mốc cắt: nếu T41 (LVS top) xong quá trễ thì bỏ (3) và (4).

## D. Lịch sử quyết định
- 2026-11-28 – Chốt mục B, C theo đề xuất; người dùng xác nhận, giảng viên cho tự do.
- 2026-11-28 – Chọn Docker iic-osic-tools làm môi trường thực thi vì host WSL 
  thiếu xschem/ngspice/magic/netgen (bằng chứng: logs/T00_env_check.log).