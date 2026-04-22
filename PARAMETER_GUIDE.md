# Giải thích Tham số Input File & Ảnh hưởng

## 📝 Tham số trong `mos2_scf_simple.in`

---

## 1. `conv_thr` (Convergence Threshold)

### Ý nghĩa:
- **Ngưỡng dừng** SCF calculation
- Khi energy thay đổi **nhỏ hơn** giá trị này → calculation dừng

### Cách hoạt động:
```python
if abs(E_new - E_old) < conv_thr:
    print("Convergence achieved!")
    break
```

### Các giá trị phổ biến:

| Giá trị | Độ chính xác | Thời gian | Khi nào dùng |
|---------|--------------|-----------|--------------|
| `1.0E-04` | Thấp | Nhanh (~10 min) | Test, debug |
| `1.0E-06` | Trung bình | Bình thường (~30 min) | Production |
| `1.0E-08` | Cao | Chậm (~60 min) | **Hiện tại của bạn** |
| `1.0E-10` | Rất cao | Rất chậm (~2 hours) | Publication quality |

### Ảnh hưởng khi thay đổi:

```fortran
# HIỆN TẠI (quá chặt)
conv_thr = 1.0E-08
→ Cần accuracy 0.00000001 Ry
→ Có thể KHÔNG bao giờ converge!
→ Time: 60+ minutes (hoặc infinite)

# KHUYẾN NGHỊ (hợp lý)
conv_thr = 1.0E-06
→ Cần accuracy 0.000001 Ry
→ Convergence dễ đạt hơn
→ Time: 20-30 minutes
→ Chênh lệch energy: ~0.000001 Ry (~0.00003 eV)
```

### Kết luận:
- **Giảm conv_thr**: Nhanh hơn nhưng kém chính xác hơn
- **Tăng conv_thr**: Chính xác hơn nhưng lâu hơn (hoặc không converge)

---

## 2. `mixing_beta` (Mixing Parameter)

### Ý nghĩa:
- Hệ số mixing electron density giữa các iterations
- Quyết định mức độ "tin" vào charge density mới

### Công thức:
```python
rho_new = (1 - beta) * rho_old + beta * rho_output
```

### Các giá trị:

| Giá trị | Hành vi | Ưu điểm | Nhược điểm |
|---------|---------|---------|------------|
| `0.1` | Chậm, ổn định | Khó oscillate | Rất lâu |
| `0.5` | Trung bình | Balance | Bình thường |
| `0.7` | Nhanh | **Hiện tại** | Có thể oscillate |
| `0.9` | Rất nhanh | Khá khi converge | Dễ oscillate |

### Ảnh hưởng khi thay đổi:

```fortran
# HIỆN TẠI (nhanh nhưng不稳定)
mixing_beta = 0.7
→ Tin 70% vào charge density mới
→ Nhanh converge NẾU ổn định
→ Dễ oscillate nếu không ổn định

# ALTERNATIVE (chậm hơn nhưng ổn định)
mixing_beta = 0.5
→ Tin 50% vào charge density mới
→ Chậm hơn nhưng ít oscillate hơn
→ Khả năng converge cao hơn

# HOẶC (nếu vẫn oscillate)
mixing_beta = 0.3
→ Tin 30% vào charge density mới
→ Rất chậm nhưng rất ổn định
→ Dùng khi không thể converge với beta cao
```

### Khi nào đổi mixing_beta?

```fortran
# CASE 1: Energy oscillate nhiều
-184.89 → -184.86 → -184.91 → -184.85
→ Giảm mixing_beta: 0.7 → 0.5

# CASE 2: Convergence quá chậm
Energy thay đổi rất ít mỗi iteration
→ Tăng mixing_beta: 0.7 → 0.8

# CASE 3: Không converge nào
→ Thêm: electron_maxstep = 100
→ Hoặc dùng mixing_mode = 'local-TF'
```

---

## 3. `ecutwfc` (Wavefunction Cutoff)

### Ý nghĩa:
- **Energy cutoff** cho plane-wave basis set
- Quyết định số lượng basis functions

### Ảnh hưởng:

```fortran
ecutwfc = 40.0  # Nhanh, kém chính xác
ecutwfc = 50.0  # Balance (hiện tại)
ecutwfc = 60.0  # Chậm, chính xác
ecutwfc = 80.0  # Rất chậm, rất chính xác
```

### Trade-off:
```
Tăng ecutwfc
  ↓
Nhiều plane waves hơn
  ↓
Chính xác hơn NÊN chậm hơn
  ↓
Memory & time tăng
```

---

## 4. `K_POINTS` (k-points Grid)

### Ý nghĩa:
- Số điểm mẫu trong Brillouin zone
- Ảnh hưởng đến accuracy của integration

### Ảnh hưởng:

```fortran
K_POINTS automatic
6 6 1   # Ít, nhanh (~10 min)
9 9 1   # Balance (hiện tại, ~30 min)
12 12 1 # Nhiều, chậm (~60 min)
15 15 1 # Rất nhiều, rất chậm (~2 hours)
```

### Convergence test:
```
6×6×1:  Eg = 1.65 eV
9×9×1:  Eg = 1.72 eV  ← Converged?
12×12:  Eg = 1.73 eV  ← Yes!
15×15:  Eg = 1.73 eV  ← No change
```

---

## 🎯 RECOMMENDATIONS CHO CASE CỦA BẠN

### Problem: SCF oscillate, không converge tại conv_thr=1.0E-08

### Solution 1: Relax conv_thr (Easy, quick)

```fortran
&CONTROL
  calculation = 'scf'
  ...
/

&SYSTEM
  ...
  conv_thr = 1.0E-06    # ← THAY ĐỔI
/

&ELECTRONS
  ...
  mixing_beta = 0.7     # Giữ nguyên
/
```

**Kết quả**: Nhanh converge (~15-20 min), accuracy đủ tốt

---

### Solution 2: Giảm mixing_beta (Nếu vẫn oscillate)

```fortran
&CONTROL
  calculation = 'scf'
  ...
/

&SYSTEM
  ...
  conv_thr = 1.0E-06    # ← THAY ĐỔI
/

&ELECTRONS
  ...
  mixing_beta = 0.5     # ← THAY ĐỔI
/
```

**Kết quả**: Ít oscillate, converge ổn định hơn

---

### Solution 3: Aggressive (Nếu vẫn không converge)

```fortran
&ELECTRONS
  conv_thr = 1.0E-05
  mixing_beta = 0.4
  electron_maxstep = 100  # Tăng max iterations
/
```

---

## 📊 COMPARISON TABLE

| Parameter | Hiện tại | Khuyến nghị | Lý do |
|-----------|----------|-------------|-------|
| `conv_thr` | 1.0E-08 | 1.0E-06 | Quá chặt, khó converge |
| `mixing_beta` | 0.7 | 0.5-0.7 | OK, có thể giảm nếu oscillate |
| `ecutwfc` | 50.0 | 50.0 | Balance tốt |
| `K_POINTS` | 9×9×1 | 9×9×1 | Đủ cho test |

---

## 💡 THỰC TẾ CHỌN GIÁ TRỊ

### Tư duy:
```
"Perfect là enemy of Good"

- conv_thr=1.0E-08: Perfect nhưng KHÔNG ĐẠT
- conv_thr=1.0E-06: Good và ĐẠT ĐƯỢC
→ Chọn 1.0E-06!
```

### Accuracy vs Time:
```
Time      Accuracy    Recommendation
────────────────────────────────────
10 min    Low         Debug/test only
20 min    Medium      ✅ Good cho learning
30 min    High       ✅ Good cho production
60+ min   Very High  Publication only
```

---

## 🔧 CÁCH SỬA FILE

### Method 1: Dùng nano (trong terminal)

```bash
cd ~/mos2_calc
nano mos2_scf_simple.in

# Edit:
# conv_thr = 1.0E-06  (thay 1.0E-08)
# mixing_beta = 0.5  (thay 0.7)

# Save: Ctrl+O, Enter
# Exit: Ctrl+X
```

### Method 2: Dùng VSCode (IDE)

```bash
# Mở file trong VSCode
code ~/mos2_calc/mos2_scf_simple.in
```

Edit, save, rồi rerun calculation.

---

## 📝 AFTER CHANGING

### Rerun calculation:

```bash
# Dừng calculation cũ (Ctrl+C)

# Clean tmp directory
rm -rf ~/mos2_calc/tmp

# Rerun
cd ~/mos2_calc
~/qe-7.5/bin/pw.x -in mos2_scf_simple.in > mos2_scf.out
```

### Monitor:

```bash
# Xem progress
watch -n 30 "grep 'estimated scf accuracy' ~/mos2_calc/mos2_scf.out | tail -3"
```

---

## 🎓 BÀI HỌC

1. **Không cần quá chặt**: conv_thr=1.0E-06 thường đủ tốt
2. **Oscillation = Bad sign**: Giảm mixing_beta
3. **Time vs Accuracy**: Balance là key
4. **Convergence không đảm bảo**: Cần thử nhiều giá trị

---

## THAM KHẢO

- [QE Input Description](https://www.quantum-espresso.org/Doc/input_pw.html)
- [SCF Convergence](https://www.quantum-espresso.org/Doc/user_guide/node10.html)

---

## TÓM TẮT

**Đổi conv_thr từ 1.0E-08 → 1.0E-06**
- ✅ Nhanh hơn 2-3x
- ✅ Dễ converge hơn
- ⚠️ Ít chính xác hơn (khác ~0.000001 Ry = 0.00003 eV)
- 💡 **Khuyến nghị**: Dùng 1.0E-06 cho learning
