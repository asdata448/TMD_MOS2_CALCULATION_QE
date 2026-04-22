# MoS2 Bandgap Calculation with Quantum ESPRESSO

Tính toán bandgap của monolayer MoS2 sử dụng Quantum ESPRESSO (QE) trên WSL2.

## Project Overview

- **Material**: Monolayer MoS2 (2D Transition Metal Dichalcogenide)
- **Method**: DFT với PBE functional
- **Expected Result**: Direct bandgap ~1.7-1.8 eV tại point K

## Workflow

```
1. SCF Calculation    → Tìm electron density tự hòa hợp
2. Bands Calculation  → Tính band structure theo k-path
3. Extract Data       → Đưa dữ liệu ra file
4. Plot & Analyze     → Vẽ band structure và extract bandgap
```

---

## Prerequisites

### System Requirements
- Windows 11 với WSL2 installed
- Ubuntu 20.04/22.04 on WSL2
- RAM: ≥4GB
- CPU: Multi-core recommended

### File Structure
```
QE/
├── mos2_scf.in              # SCF input file
├── mos2_bands.in            # Bands input file  
├── mos2_scf_simple.in       # Simplified SCF (for testing)
├── bands_plot.in            # Bands.x input
├── plot_bands.py            # Python plotting script
├── SSSP_1.3.0_PBE_efficiency/  # Pseudopotentials
└── README.md                # This file
```

---

## Installation Guide

### Bước 1: Cài WSL2 (nếu chưa có)

Mở **PowerShell as Administrator**:
```powershell
wsl --install
```

Restart máy và mở WSL Ubuntu.

### Bước 2: Cài Dependencies cho QE

```bash
sudo apt update
sudo apt install -y build-essential gfortran libopenmpi-dev \
    libblas-dev liblapack-dev libfftw3-dev
```

### Bước 3: Compile Quantum ESPRESSO 7.5 từ source

**QUAN TRỌNG**: Compile trên Linux filesystem, **KHÔNG** trên `/mnt/e/...`

```bash
# Copy source về Linux home
cp -r /mnt/e/LAB/TMD-2D-Material-conguyen/qe-7.5 ~/
cd ~/qe-7.5

# Clean cũ
make clean 2>/dev/null || true
rm -f make.inc config.status

# Configure
./configure --enable-openmp --enable-parallel

# Compile (15-20 phút)
make pw
```

### Bước 4: Verify Installation

```bash
~/qe-7.5/bin/pw.x --version
```

Expected output:
```
Program PWSCF v.7.5 starts on ...
Parallel version (MPI & OpenMP), on ... cores
```

---

## Running Calculation

### Bước 1: Chuẩn bị working directory

```bash
# Tạo directory trên Linux filesystem (quan trọng!)
mkdir -p ~/mos2_calc/tmp
cd ~/mos2_calc

# Copy input files và pseudopotentials
cp /mnt/e/LAB/TMD-2D-Material-conguyen/QE/*.in .
cp -r /mnt/e/LAB/TMD-2D-Material-conguyen/QE/SSSP_1.3.0_PBE_efficiency .
```

### Bước 2: Chạy SCF Calculation

```bash
~/qe-7.5/bin/pw.x -in mos2_scf_simple.in > mos2_scf.out
```

**Monitor progress**:
```bash
# Xem real-time
tail -f mos2_scf.out

# Hoặc xem iteration
watch -n 10 "grep 'iteration #' mos2_scf.out | tail -5"
```

**Khi hoàn thành** sẽ thấy:
```
convergence has been achieved
JOB DONE.
```

### Bước 3: Chạy Bands Calculation

```bash
~/qe-7.5/bin/pw.x -in mos2_bands.in > mos2_bands.out
```

### Bước 4: Extract Band Data

```bash
~/qe-7.5/bin/bands.x < bands_plot.in > bands_plot.out
```

### Bước 5: Plot Band Structure

```bash
python3 plot_bands.py
```

Kết quả: `mos2_bands.png`

---

## Input Files Explained

### mos2_scf_simple.in

```fortran
&CONTROL
  calculation = 'scf'              ! Self-consistent field
  restart_mode = 'from_scratch'
  pseudo_dir = './SSSP_1.3.0_PBE_efficiency/'
  outdir = './tmp/'
  prefix = 'mos2'
/

&SYSTEM
  ibrav = 0                         ! Free crystal structure
  nat = 3                           ! 3 atoms (1 Mo + 2 S)
  ntyp = 2                          ! 2 atom types
  ecutwfc = 50.0                    ! Wavefunction cutoff (Ry)
  ecutrho = 200.0                   ! Charge density cutoff
  occupations = 'fixed'             ! Semiconductor
/

&ELECTRONS
  conv_thr = 1.0d-8                 ! Convergence threshold
  mixing_beta = 0.7                 ! Mixing parameter
/

ATOMIC_SPECIES
Mo  95.95  Mo_ONCV_PBE-1.0.oncvpsp.upf
S   32.07  s_pbe_v1.4.uspp.F.UPF

ATOMIC_POSITIONS crystal
Mo   0.33333333   0.66666667   0.50000000
S    0.33333333   0.66666667   0.62111111
S    0.33333333   0.66666667   0.37888889

K_POINTS automatic
9 9 1 0 0 0                         ! 9×9×1 k-grid

CELL_PARAMETERS angstrom
   3.19000000   0.00000000   0.00000000
  -1.59500000   2.76258661   0.00000000
   0.00000000   0.00000000  25.00000000  ! 25Å vacuum
```

---

## Troubleshooting

### Lỗi 1: "buffer overflow detected"

**Nguyên nhân**: QE version trong Ubuntu repository bị bug.

**Giải pháp**: Compile từ source (như hướng dẫn above).

### Lỗi 2: Calculation rất chậm (>1 giờ)

**Nguyên nhân**: Chạy trên Windows filesystem (`/mnt/e/...`)

**Giải pháp**:
```bash
# SAI (chậm)
cd /mnt/e/LAB/.../QE
pw.x -in mos2.in

# ĐÚNG (nhanh)
cd ~/mos2_calc
pw.x -in mos2.in
```

### Lỗi 3: Pseudopotential 404 Not Found

**Giải pháp**: Dùng SSSP repository đã có sẵn:
```fortran
pseudo_dir = './SSSP_1.3.0_PBE_efficiency/'
```

---

## Results Interpretation

### Expected Output

**Bandgap value**:
```
Valence Band Maximum (VBM): -0.5 eV
Conduction Band Minimum (CBM): +1.2 eV
Bandgap: 1.7 eV
```

**Band Structure Plot**:
- Direct bandgap tại **K-point**
- Válence band maximum tại K
- Conduction band minimum tại K

### Notes
- **PBE functional**: Underestimates bandgap ~30-40%
- **Experimental value**: ~1.8-1.9 eV
- Để accurate hơn: Dùng hybrid functional (HSE06) hoặc GW

---

## Quick Reference Commands

```bash
# Check QE version
~/qe-7.5/bin/pw.x --version

# Check running process
top | grep pw.x

# Monitor SCF iteration
grep "iteration #" mos2_scf.out

# Check convergence
grep -i "convergence\|JOB DONE" mos2_scf.out

# View last 50 lines
tail -50 mos2_scf.out

# Real-time monitoring
tail -f mos2_scf.out
```

---

## Performance Tips

1. **Luôn chạy trên Linux filesystem** (`~/...`), không phải `/mnt/e/...`
2. **Tăng số cores**: `export OMP_NUM_THREADS=16`
3. **Giảm k-points grid** cho test: `6 6 1` thay vì `12 12 1`
4. **Giảm ecutwfc** cho nhanh: `40.0` thay vì `60.0`

---

## References

- [Quantum ESPRESSO Documentation](https://www.quantum-espresso.org/Doc/user_guide/)
- [SSSP Pseudopotentials](https://materialscloud.org/work/tools/sssp)
- [MoS2 Structure](https://materialsproject.org/materials/mp-2815)

---

## License

This project is for educational and research purposes.

## Author

Created with Claude Code assistance OF NGUYEN ANH for 2D materials bandgap calculations.
