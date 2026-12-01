# 4-bit Full-Custom ALU (SkyWater SKY130A)

Thiết kế và phân tích mạch **ALU 4-bit Full-Custom** (8 phép toán: `ADD`, `SUB`, `AND`, `OR`, `XOR`, `NOT`, `SHL`, `SHR`) trên công nghệ **SkyWater `sky130A` (1.8 V)**.

- **Quy mô:** 488 MOSFET (`244P + 244N`), bố cục phân cấp 5 cấp (`53.000 × 100.950 µm = 5350.350 µm²`)
- **Sign-off:** `0` lỗi DRC (`drc(full)`), Netgen LVS `Circuits match uniquely.`, xuất `layout/top/top_alu4.gds`
- **Hiệu năng (`tt`, `1.8 V`, `CL = 10 fF`):** Pre-layout `tpd = 822.59 ps`, Post-layout PEX `tpd = 1755.04 ps` (`24/24` vector hồi quy PASS)
- **Kiểm chứng ngược RTL:** `2048/2048` vector khớp 100%

Xem báo cáo đầy đủ tại: [**`reports/FINAL_REPORT_ALU4.md`**](reports/FINAL_REPORT_ALU4.md)

[reports/t38_top_alu4_layout.png]
