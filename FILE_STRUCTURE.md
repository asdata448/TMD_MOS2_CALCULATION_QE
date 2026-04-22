# Cấu trúc File & Ý nghĩa

## TỔNG QUAN

```
QE/
├── mos2_scf.in              # Input: SCF calculation
├── mos2_bands.in            # Input: Bands calculation
├── mos2_scf_simple.in       # Input: Simplified SCF (test)
├── bands_plot.in            # Input: Bands.x (extract data)
├── plot_bands.py            # Script: Plot band structure
├── SSSP_1.3.0_PBE_efficiency/ # Pseudopotential files
├── README.md                # Documentation
├── OUTPUT_GUIDE.md          # Hướng dẫn đọc output
├── setup.sh                 # Setup automation script
└── .gitignore               # Git ignore file
```

---

## CHI TIẾT TỪNG FILE

### 📝 INPUT FILES (`.in`)

#### `mos2_scf.in` → **SCF Calculation**
**Mục đích**: Tìm electron density tự hòa hợp (self-consistent field)

**Input cho**: `pw.x -in mos2_scf.in`

**Nội dung chính**:
```
&CONTROL
  calculation = 'scf'          ← Loại tính toán
  pseudo_dir = './.../'         ← Thư mục pseudopotential
  outdir = './tmp/'             ← Thư mục output

&SYSTEM
  ecutwfc = 60.0                ← Cutoff energy
  nat = 3                       ← Số atoms
  ntyp = 2                      ← Số loại atoms

ATOMIC_SPECIES
  Mo  95.95  Mo.UPF             ← Pseudopotential cho Mo
  S   32.07  S.UPF              ← Pseudopotential cho S

ATOMIC_POSITIONS crystal
  Mo  0.333  0.666  0.500       ← Tọa độ Mo
  S   0.333  0.666  0.621       ← Tọa độ S (trên)
  S   0.333  0.666  0.378       ← Tọa độ S (dưới)

K_POINTS automatic
  12 12 1 0 0 0                 ← K-points grid (12×12×1)

CELL_PARAMETERS angstrom
  ...                           ← Lattice vectors
```

**Output**: `mos2_scf.out`, `tmp/mos2.save/` (charge density, wavefunction)

---

#### `mos2_scf_simple.in` → **Simplified SCF**
**Mục đích**: SCF với tham số đơn giản hơn (cho testing)

**Khác với `mos2_scf.in`**:
- `ecutwfc = 50.0` (thay vì 60.0) → Nhanh hơn
- `K_POINTS 9 9 1` (thay vì 12 12 1) → Ít k-points hơn
- Không có `degauss` (không smearing)

**Khi nào dùng?**
- Test calculation nhanh
- Kiểm tra pseudopotential OK
- Debug vấn đề

---

#### `mos2_bands.in` → **Bands Calculation**
**Mục đích**: Tính band structure theo đường k-path

**Input cho**: `pw.x -in mos2_bands.in`

**Khác với SCF**:
```
&CONTROL
  calculation = 'bands'        ← KHÔNG phải 'scf'!

K_POINTS crystal
  6                             ← 6 k-points theo đường
  Gamma  0.0  0.0  0.0  1.0      ← Γ point
  M      0.5  0.0  0.0  1.0      ← M point
  K      0.333 0.333 0.0  1.0      ← K point
  ...                           ← Γ-K'-M'-Γ
```

**Output**: `mos2_bands.out`, `mos2_bands.dat` (chưa plot được)

---

#### `bands_plot.in` → **Bands.x Input**
**Mục đích**: Extract band data từ `mos2_bands.dat` → file có thể plot

**Input cho**: `bands.x < bands_plot.in`

**Nội dung**:
```
&BANDS
  prefix = 'mos2'
  outdir = './tmp/'
  filband = 'mos2_bands.dat'    ← File output
/

&PLOT
  nplot = 1
  fileout = 'mos2_bands.dat.gnu' ← File để plot
/
```

**Output**: `mos2_bands.dat.gnu` (dạng có thể plot bằng Python)

---

### 🐍 PYTHON SCRIPTS

#### `plot_bands.py` → **Plotting Script**
**Mục đích**:
- Đọc `mos2_bands.dat.gnu`
- Plot band structure
- Tính bandgap (VBM, CBM)

**Cách chạy**:
```bash
python3 plot_bands.py
```

**Output**:
- `mos2_bands.png` → Band structure plot
- Terminal → Bandgap value

**Cần cài**:
```bash
sudo apt install python3-matplotlib python3-numpy
```

---

### 📁 THỨ MỤC

#### `SSSP_1.3.0_PBE_efficiency/` → **Pseudopotentials**
**Mục đích**: Chứa pseudopotential files cho tất cả elements

**File quan trọng cho MoS2**:
```
Mo_ONCV_PBE-1.0.oncvpsp.upf  ← Molybdenum PP
s_pbe_v1.4.uspp.F.UPF        ← Sulfur PP
```

**Pseudopotential là gì?**
- File chứa electron core-valence interaction
- Thay thế core electrons bởI effective potential
- Giảm số electrons cần tính → Nhanh hơn

**SSSP**: Standard Solid State Pseudopotentials
- Bộ PP chất lượng cao, đã verified
- PBE functional (GGA)
- Efficiency version (cân bằng tốc độ/độ chính xác)

---

### 📄 DOCUMENTATION

#### `README.md` → **Main Documentation**
- Installation guide
- Workflow overview
- Input file explanation
- Troubleshooting
- Quick reference

---

#### `OUTPUT_GUIDE.md` → **Output Reading Guide**
- Giải thích từng phần của `mos2_scf.out`
- Ý nghĩa các số liệu
- Cách monitoring
- Dấu hiệu convergence

---

#### `FILE_STRUCTURE.md` → **File này**
- Giải thích cấu trúc project
- Ý nghĩa từng file
- Workflow giữa các files

---

### 🔧 SCRIPTS

#### `setup.sh` → **Automation Script**
**Mục đích**: Tự động setup môi trường

**Cách chạy**:
```bash
bash setup.sh
```

**Tự động làm**:
1. Check WSL
2. Install dependencies
3. Compile QE (nếu chưa)
4. Copy files sang `~/mos2_calc`
5. Create aliases

---

### 📁 OUTPUT FILES (tạo sau khi chạy)

```
tmp/                           ← Thư mục tạm
├── mos2.save/                 ← Charge density + wavefunction
├── mos2.wfc*                  ← Wavefunction files
└── ...

mos2_scf.out                   ← SCF output (log)
mos2_bands.out                 ← Bands output (log)
mos2_bands.dat                 ← Raw band data
mos2_bands.dat.gnu             ← Band data để plot
mos2_bands.png                 ← Band structure plot
```

---

## WORKFLOW GIỮA CÁC FILES

```
1. mos2_scf_simple.in
   ↓ (pw.x)
   mos2_scf.out + tmp/mos2.save/
   
2. mos2_bands.in (dùng charge density từ bước 1)
   ↓ (pw.x)
   mos2_bands.out + mos2_bands.dat
   
3. bands_plot.in
   ↓ (bands.x)
   mos2_bands.dat.gnu
   
4. plot_bands.py
   ↓ (python3)
   mos2_bands.png + bandgap value
```

---

## CÁC FILE KHÁC

### `.gitignore`
Loại bỏ file không cần push lên GitHub:
- `*.out` (output files)
- `tmp/` (thư mục tạm)
- `*.png` (plots)
- `__pycache__/` (Python cache)

---

## TÓM TẮT NHANH

| File | Input cho | Output | Mục đích |
|------|-----------|--------|----------|
| `mos2_scf_simple.in` | `pw.x` | `mos2_scf.out` | Tìm charge density |
| `mos2_bands.in` | `pw.x` | `mos2_bands.dat` | Tính bands |
| `bands_plot.in` | `bands.x` | `*.dat.gnu` | Extract data |
| `plot_bands.py` | `python3` | `*.png` | Plot + bandgap |

---

## THAM KHẢO

- [QE Input File Description](https://www.quantum-espresso.org/Doc/input_pw.html)
- [Pseudopotentials](https://materialscloud.org/work/tools/sssp)
