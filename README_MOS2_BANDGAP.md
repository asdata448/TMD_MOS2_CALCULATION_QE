# Workflow tính bandgap MoS2 bằng Quantum ESPRESSO

## Tổng quan
Workflow gồm 3 bước chính:
1. **SCF**: Tự hòa hợp electron density
2. **Bands**: Tính band structure theo đường k-path
3. **Plot**: Vẽ và extract bandgap

---

## BƯỚC 1: SCF Calculation

**Mục tiêu:** Tìm cấu trúc electron ổn định

**File:** `mos2_scf.in`

**Tham số quan trọng:**
- `ecutwfc = 60.0`: Cutoff energy cho wavefunction (Ry)
- `ecutrho = 480.0`: Cutoff energy cho charge density (4×ecutwfc)
- `K_POINTS 12 12 1`: Grid k-points (monolayer nên z=1)
- `CELL_PARAMETERS`: Vacuum layer 25Å theo z-direction

**Chạy:**
```bash
mpirun -np 4 pw.x -in mos2_scf.in > mos2_scf.out
```

---

## BƯỚC 2: Bands Calculation

**Mục tiêu:** Tính energy bands theo đường k-path trong Brillouin zone

**File:** `mos2_bands.in`

**Đường k-path cho MoS2 (2H hexagonal):**
```
Γ → M → K → Γ → K' → M' → Γ
```

**Chạy:**
```bash
mpirun -np 4 pw.x -in mos2_bands.in > mos2_bands.out
```

---

## BƯỚC 3: Extract Band Structure

**Mục tiêu:** Đưa dữ liệu band ra file để plot

**File:** `bands_plot.in`

**Chạy:**
```bash
bands.x < bands_plot.in > bands_plot.out
```

**Output:**
- `mos2_bands.dat.gnu`: Dữ liệu band để plot

---

## BƯỚC 4: Plot & Extract Bandgap

**File:** `plot_bands.py`

**Chạy:**
```bash
python plot_bands.py
```

**Kết quả:**
- VBM (Valence Band Maximum)
- CBM (Conduction Band Minimum)
- Bandgap = CBM - VBM
- File `mos2_bands.png`

---

## Lưu ý quan trọng:

### 1. Vacuum Layer (cho 2D materials)
```
CELL_PARAMETERS angstrom
  ...  ...  25.0  # ≥20Å để tránh tương tác giữa các layer
```

### 2. K-points Path
- Monolayer MoS2 có symmetry points: Γ, M, K
- Direct bandgap tại point K

### 3. Pseudopotential
- Dùng PBE functional (có thể underestimate bandgap ~30-40%)
- Để accurate hơn, dùng HSE06 hybrid functional

### 4. Convergence
- Tăng `ecutwfc` nếu chưa converge
- Test convergence với k-points grid

---

## Expected Results (PBE):
- Monolayer MoS2: **~1.7-1.8 eV** (direct gap at K)
- Experimental: ~1.8-1.9 eV
