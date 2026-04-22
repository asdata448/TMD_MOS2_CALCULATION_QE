# Hướng dẫn đọc và hiểu Quantum ESPRESSO Output

## Phân tích chi tiết file `mos2_scf.out`

---

## 1. SYSTEM INFORMATION

```
Program PWSCF v.7.5 starts on 22Apr2026 at 21: 6:54
Parallel version (MPI & OpenMP), running on      16 processor cores
```

**Ý nghĩa:**
- QE version 7.5 đang chạy
- Sử dụng 16 cores song song (OpenMP)
- Date/time khi calculation bắt đầu

---

## 2. STRUCTURE INFORMATION

```
bravais-lattice index     =            0
lattice parameter (alat)  =       6.0282  a.u.
unit-cell volume          =    1486.7680 (a.u.)^3
number of atoms/cell      =            3
number of atomic types    =            2
number of electrons       =        26.00
number of Kohn-Sham states=           13
```

**Giải thích:**

| Tham số | Giá trị | Ý nghĩa |
|---------|---------|---------|
| `ibrav` | 0 | Free crystal structure (tự define lattice vectors) |
| `alat` | 6.0282 a.u. | Lattice constant (1 a.u. = 0.529 Å) |
| `volume` | 1486.77 a.u.³ | Volume của unit cell |
| `nat` | 3 | Số lượng atoms (1 Mo + 2 S) |
| `ntyp` | 2 | Số loại atoms (Mo, S) |
| `electrons` | 26.00 | Tổng electrons trong cell |
| `Kohn-Sham states` | 13 | Số electronic states (bands) |

---

## 3. CALCULATION PARAMETERS

```
kinetic-energy cutoff     =      50.0000  Ry
charge density cutoff     =     200.0000  Ry
scf convergence threshold =      1.0E-08
mixing beta               =       0.7000
number of iterations used =            8
```

**Ý nghĩa:**

- `ecutwfc = 50 Ry`: Cutoff energy cho wavefunction
  - Càng cao càng chính xác nhưng càng chậm
  - 50 Ry ~ 680 eV (đủ cho PBE)

- `ecutrho = 200 Ry`: Cutoff cho charge density
  - Thường = 4×ecutwfc cho ultrasoft PP

- `conv_thr = 1.0E-08`: Ngưỡng convergence
  - Khi energy thay đổi < 10⁻⁸ Ry → converge
  - Có thể tăng lên 1.0E-06 để nhanh hơn

- `mixing_beta = 0.7`: Hệ số mixing electron density
  - Gần 1.0 → nhanh hơn nhưng có thể oscillate
  - Gần 0.0 → chậm nhưng stable

---

## 4. PSEUDOPOTENTIAL INFORMATION

```
PseudoPot. # 1 for Mo read from file:
  Pseudo is Norm-conserving, Zval = 14.0
  Generated using ONCVPSP code by D. R. Hamann

PseudoPot. # 2 for S  read from file:
  Pseudo is Ultrasoft + core correction, Zval = 6.0
```

**Giải thích:**

- **Zval**: Số electrons valence
  - Mo: 14 electrons (4d⁵5s¹)
  - S: 6 electrons (3s²3p⁴)

- **Type**: Loại pseudopotential
  - **Norm-conserving**: Chính xác, chậm
  - **Ultrasoft**: Nhanh hơn, cần cutoff cao hơn

---

## 5. K-POINTS SAMPLING

```
number of k points=    25
```

**Ý nghĩa:**
- Grid `9 9 1` → 25 k-points trong Brillouin zone
- Monolayer nên z=1
- Càng nhiều k-points càng chính xác nhưng càng chậm

---

## 6. SCF ITERATIONS (QUAN TRỌNG NHẤT!)

```
iteration #  1     ecut=    50.00 Ry     beta= 0.70
...
total energy              =    -184.75759517 Ry
estimated scf accuracy    <       0.16032261 Ry

iteration #  2     ecut=    50.00 Ry     beta= 0.70
...
total energy              =    -184.59146708 Ry
estimated scf accuracy    <       9.30411230 Ry

iteration #  3     ecut=    50.00 Ry     beta= 0.70
...
total energy              =    -184.68573379 Ry
estimated scf accuracy    <       2.67119517 Ry
```

### Cách đọc:

**Iteration số**: `iteration #  3` → Lần lặp thứ 3

**Total energy**: `total energy = -184.68573379 Ry`
- Energy HỆ THỐNG (càng ÂM càng ổn định)
- Theo thời gian sẽ converge đến giá trị cố định

**Estimated accuracy**: `estimated scf accuracy < 2.67119517 Ry`
- Ước lượng sai số còn lại
- **Càng NHỎ càng tốt**
- Khi `< 1.0E-06` → gần converge

### Timeline estimate:

```
Iteration   CPU Time    Thời gian thực
   # 1        91.5s      ~2 phút
   # 2       +341s       ~6 phút
   # 3       +337s       ~6 phút
   # 4       +340s       ~6 phút
   ...        ...         ...
```

### Dấu hiệu convergence:

**✅ GOOD:**
```
Energy:  -184.68 → -184.72 → -184.73 → -184.731
         (converge đến giá trị cố định)
Accuracy: 0.1 → 0.01 → 0.001 → 1.0E-06
         (giảm dần)
```

**⚠️ WARNING:**
```
Energy:  -184.68 → -184.59 → -184.72 → -184.65
         (oscillate nhiều)
Accuracy: 0.1 → 9.3 → 2.6 → 5.4
         (không giảm đều)
```

---

## 7. CONVERGENCE ACHIEVED

Khi calculation xong, sẽ thấy:

```
convergence has been achieved in   12 iterations

     total energy              =    -184.73123456 Ry
     one-electron contribution =     ... Ry
     hartree contribution      =     ... Ry
     xc contribution           =     ... Ry
     ewald contribution        =     ... Ry

!    total cpu time spent up to now is       2345.6 secs

     The exit code is 0      -  Lucky convergence

     JOB DONE.
```

**Ý nghĩa:**

| Dòng | Ý nghĩa |
|------|---------|
| `convergence has been achieved` | ✅ SCF đã converge! |
| `12 iterations` | Cần 12 lần lặp |
| `total energy` | Energy cuối cùng của hệ |
| `cpu time` | Tổng thời gian CPU |
| `exit code is 0` | Success (không có lỗi) |
| `JOB DONE` | Calculation hoàn tất |

---

## 8. CÁC VẤN ĐỀ THƯỜNG GẶP

### Warning: "using ibrav=0 with symmetry is DISCOURAGED"

```
Message from routine setup:
using ibrav=0 with symmetry is DISCOURAGED, use correct ibrav instead
```

**Ý nghĩa:**
- Chỉ là warning, KHÔNG phải lỗi
- ibrav=0 (free structure) vẫn chạy được
- Có thể bỏ qua

### Negative charge density

```
negative rho (up, down):  7.749E-07 0.000E+00
```

**Ý nghĩa:**
- Charge density âm (numerical artifact)
- Giá trị nhỏ (< 1.0E-05) = bình thường
- Nếu > 1.0E-04 → có vấn đề

---

## 9. CÁCH MONITORING

### Check iteration progress:

```bash
# Xem iteration đến đâu
grep "iteration #" mos2_scf.out | tail -5

# Xem energy convergence
grep "total energy" mos2_scf.out | tail -10

# Xem accuracy
grep "estimated scf accuracy" mos2_scf.out | tail -10
```

### Real-time monitoring:

```bash
# Watch iterations change
watch -n 30 "grep 'iteration #' mos2_scf.out | tail -3"

# Watch energy converge
watch -n 30 "grep 'total energy' mos2_scf.out | tail -3"
```

---

## 10. TỔNG KẾT

### Minimum để kiểm tra:

```bash
# 1. Có chạy thành công không?
tail -20 mos2_scf.out | grep "JOB DONE"

# 2. Energy converge không?
grep "total energy" mos2_scf.out | tail -5

# 3. Bao lâu thì xong?
grep "cpu time" mos2_scf.out | tail -1
```

### File output quan trọng:

```
mos2_scf.out           → SCF output
mos2_bands.out         → Bands output
mos2_bands.dat.gnu     → Band data để plot
mos2.save/             → Wavefunction output (chứa charge density)
```

---

## THAM KHẢO

- [QE Output Documentation](https://www.quantum-espresso.org/Doc/user_guide/node10.html)
- [Understanding SCF](https://www.quantum-espresso.org/Doc/input_pw.html)
