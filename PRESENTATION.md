# Thuyết trình: Tính toán Bandgap MoS2 với Quantum ESPRESSO

---

## SLIDE 1: Title Slide

**Tính toán Bandgap của Monolayer MoS2 sử dụng Quantum ESPRESSO**

Người thực hiện: [Tên của bạn]
Ngày: [Ngày thực hiện]
Công cụ: Quantum ESPRESSO 7.5, WSL2 Ubuntu

---

## SLIDE 2: Giới thiệu

### Mục tiêu:
- Tính bandgap của monolayer MoS2
- Sử dụng phương pháp DFT (Density Functional Theory)
- Hiểu workflow tính toán vật lý tính từ đầu

### Tại sao MoS2?
- 2D Transition Metal Dichalcogenide (TMD)
- Ứng dụng: Electronics, optoelectronics, catalysis
- Bandgap ~1.8-1.9 eV (experimental)

---

## SLIDE 3: Lý thuyết - DFT & Bandgap

### Density Functional Theory (DFT)
- Phương pháp tính cấu trúc electronic từ first-principles
- Giải Schrodinger equation cho hệ nhiều electrons
- Sử dụng Kohn-Sham equations

### Bandgap là gì?
- Khoảng cách giữa Valence Band (VB) và Conduction Band (CB)
- Direct vs Indirect bandgap
- **Monolayer MoS2**: Direct bandgap tại K-point

---

## SLIDE 4: Công cụ - Quantum ESPRESSO

### Quantum ESPRESSO là gì?
- Open-source suite cho tính toán vật lý tính từ đầu
- Phương pháp: DFT, DFT+U, TD-DPT, v.v.
- Website: [quantum-espresso.org](https://www.quantum-espresso.org)

### Môi trường thực hiện:
- **WSL2 Ubuntu** trên Windows 11
- **QE 7.5** (compile từ source)
- **SSSP v1.3.0** pseudopotentials

---

## SLIDE 5: Workflow Tính toán

```
┌─────────────────────────────────────────┐
│  BƯỚC 1: SCF Calculation              │
│  Tìm electron density tự hòa hợp       │
└──────────────┬──────────────────────────┘
               ↓
┌─────────────────────────────────────────┐
│  BƯỚC 2: Bands Calculation            │
│  Tính band structure theo k-path       │
└──────────────┬──────────────────────────┘
               ↓
┌─────────────────────────────────────────┐
│  BƯỚC 3: Extract Data                 │
│  Đưa dữ liệu bands ra file             │
└──────────────┬──────────────────────────┘
               ↓
┌─────────────────────────────────────────┐
│  BƯỚC 4: Plot & Analysis              │
│  Vẽ band structure + extract bandgap   │
└─────────────────────────────────────────┘
```

---

## SLIDE 6: BƯỚC 1 - SCF Calculation

### Mục đích:
Tìm electron density ρ(r) tự hòa hợp (self-consistent)

### Input file: `mos2_scf_simple.in`

**Tham số quan trọng:**
- `ecutwfc = 50 Ry` → Wavefunction cutoff
- `ecutrho = 200 Ry` → Charge density cutoff  
- `K_POINTS 9 9 1` → 9×9×1 k-grid
- `conv_thr = 1.0E-08` → Convergence threshold

### Structure:
- **3 atoms**: 1 Mo ở giữa, 2 S ở 2 bên
- **Vacuum layer**: 25 Å (tránh periodic interaction)

---

## SLIDE 7: SCF Process

### SCF Iterations:

```
Iteration #  1:  E = -184.758 Ry
Iteration #  2:  E = -184.591 Ry
Iteration #  3:  E = -184.686 Ry
...
Iteration # 12:  E = -184.731 Ry ✓ CONVERGED
```

### Convergence Criteria:
- Energy thay đổi < 10⁻⁸ Ry
- Estimated scf accuracy < 10⁻⁶ Ry

### Output:
- `mos2_scf.out`: Log file
- `tmp/mos2.save/`: Charge density, wavefunction

---

## SLIDE 8: BƯỚC 2 - Bands Calculation

### Mục đích:
Tính energy bands tại từng k-point theo đường trong Brillouin zone

### K-path cho hexagonal structure:
```
Γ → M → K → Γ → K' → M' → Γ
```

### Input file: `mos2_bands.in`

```fortran
K_POINTS crystal
6
Gamma  0.0  0.0  0.0  1.0
M      0.5  0.0  0.0  1.0
K      0.333 0.333 0.0  1.0
...
```

---

## SLIDE 9: BƯỚC 3 & 4 - Extract & Plot

### Extract band data:
```bash
bands.x < bands_plot.in > bands_plot.out
```

### Plot with Python:
```python
# plot_bands.py
- Đọc mos2_bands.dat.gnu
- Plot band structure
- Tính VBM, CBM, bandgap
```

### Output:
- `mos2_bands.png`: Band structure plot
- Bandgap value in terminal

---

## SLIDE 10: Kết quả Dự kiến

### Monolayer MoS2:

| Đại lượng | PBE (DFT) | Experimental |
|-----------|-----------|--------------|
| Bandgap | ~1.7-1.8 eV | ~1.8-1.9 eV |
| Type | Direct (K point) | Direct (K point) |

### Band Structure:
```
Energy (eV)
   ↑
   │     CB   ___
   │         /   \___
   │    ────         ← Direct gap at K
   │VB /   
   │  /
   └─────────────────→ k-path
  Γ  M  K  Γ  K' M' Γ
```

---

## SLIDE 11: Thách thức & Giải pháp

### Thách thức 1: Buffer overflow
- **Lỗi**: QE từ Ubuntu repository bị bug
- **Giải pháp**: Compile QE 7.5 từ source

### Thách thức 2: Calculation rất chậm
- **Nguyên nhân**: Chạy trên Windows filesystem (`/mnt/e/...`)
- **Giải pháp**: Chạy trên Linux home (`~/mos2_calc`)

### Thách thức 3: Pseudopotential 404
- **Giải pháp**: Dùng SSSP repository offline

---

## SLIDE 12: Performance & Results

### Hardware:
- 16 CPU cores (OpenMP)
- RAM: 14.7 GB available

### Timing:
- SCF calculation: ~45-60 minutes
- Bands calculation: ~15-20 minutes
- Total: ~1-1.5 hours

### SCF Convergence:
- Iterations: 10-15
- Final energy: -184.73 Ry
- Accuracy: < 10⁻⁶ Ry

---

## SLIDE 13: Kiến thức thu được

### Technical Skills:
- Cài đặt và compile Quantum ESPRESSO
- Viết input files cho SCF và bands
- Monitoring convergence
- Plotting và analysis với Python

### Physics Knowledge:
- DFT theory basics
- K-points và Brillouin zone
- Pseudopotentials
- Band structure của 2D materials

---

## SLIDE 14: Ứng dụng & Hướng phát triển

### Ứng dụng hiện tại:
- Design materials cho electronics
- Tính optical properties
- Study strain effects

### Hướng phát triển:
- **Hybrid functional (HSE06)** → Bandgap chính xác hơn
- **Spin-orbit coupling** → Splitting bands
- **Many-body perturbation (GW)** → Quasiparticle energies
- **Bilayer/Multilayer** → Layer-dependent properties

---

## SLIDE 15: Kết luận

### Đã thực hiện:
✅ Setup QE 7.5 trên WSL2
✅ Tính bandgap monolayer MoS2
✅ Plot band structure
✅ Hiểu workflow DFT calculation

### Kết quả:
- Bandgap ~1.7-1.8 eV (PBE)
- Direct gap tại K-point
- Consistent với theoretical predictions

### Tài liệu tham khảo:
- Giannozzi et al., J. Phys.: Condens. Matter **21**, 395502 (2009)
- Quantum ESPRESSO Documentation
- Materials Project (materialsproject.org)

---

## SLIDE 16: Cảm ơn

**Câu hỏi?**

**Thảo luận**

---

## Appendix: Commands Reference

### Tóm tắt commands quan trọng:

```bash
# SCF Calculation
pw.x -in mos2_scf_simple.in > mos2_scf.out

# Bands Calculation  
pw.x -in mos2_bands.in > mos2_bands.out

# Extract bands
bands.x < bands_plot.in > bands_plot.out

# Plot
python3 plot_bands.py

# Monitor
tail -f mos2_scf.out
grep "iteration #" mos2_scf.out
```

---

## Notes cho người thuyết trình:

### Khi nói về SCF:
- Nhấn mạnh tầm quan trọng của convergence
- Giải thích tại sao cần nhiều iterations
- Show timeline: iteration 1 → converge

### Khi nói về bands:
- Vẽ Brillouin zone lên bảng
- Giải thích ý nghĩa k-path
- Point ra K-point nơi bandgap xảy ra

### Khi talk về results:
- So sánh PBE vs experimental
- Giải thích tại sao PBE underestimate
- Mention cần HSE06/GW để accurate hơn

### Tips:
- Có demo plot bands structure nếu có
- Show terminal output của SCF convergence
- Chia experience debugging QE
