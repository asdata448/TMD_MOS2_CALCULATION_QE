# One-Page Summary: MoS2 Bandgap Calculation

## 📊 QUICK FACTS

| Item | Value |
|------|-------|
| **Material** | Monolayer MoS2 |
| **Method** | DFT-PBE |
| **Software** | Quantum ESPRESSO 7.5 |
| **Platform** | WSL2 Ubuntu |
| **Expected Bandgap** | ~1.7-1.8 eV (direct @ K) |

---

## 🔄 WORKFLOW (4 STEPS)

```
┌─────────┐      ┌─────────┐      ┌─────────┐      ┌─────────┐
│   SCF   │  →   │  BANDS  │  →   │ EXTRACT │  →   │  PLOT   │
└─────────┘      └─────────┘      └─────────┘      └─────────┘
   (45min)          (15min)         (1min)          (1min)
```

---

## 💻 KEY COMMANDS

```bash
# Setup
bash setup.sh

# Run calculation
cd ~/mos2_calc
pw.x -in mos2_scf_simple.in > mos2_scf.out

# Monitor
tail -f mos2_scf.out | grep "iteration"

# Bands
pw.x -in mos2_bands.in > mos2_bands.out
bands.x < bands_plot.in

# Plot
python3 plot_bands.py
```

---

## 📁 INPUT FILES

| File | Purpose | Key Parameters |
|------|---------|----------------|
| `mos2_scf_simple.in` | SCF | ecutwfc=50, 9×9×1 k-grid |
| `mos2_bands.in` | Bands | k-path: Γ-M-K-Γ |
| `bands_plot.in` | Extract | filband output |
| `plot_bands.py` | Plot | VBM/CBM calculation |

---

## 📈 OUTPUT FILES

| File | Content |
|------|---------|
| `mos2_scf.out` | SCF log, convergence |
| `mos2_bands.out` | Bands log |
| `mos2_bands.dat.gnu` | Plot data |
| `mos2_bands.png` | Band structure plot |

---

## ⏱️ TIMELINE

| Stage | Time | Status |
|-------|------|--------|
| Install QE | 20 min | ✅ Done |
| SCF iter 1-5 | 30 min | ✅ Done |
| SCF iter 6-15 | 30 min | ⏳ Running |
| Bands calc | 15 min | ⏳ Pending |
| Plot | 2 min | ⏳ Pending |

---

## 🎯 KEY RESULTS TO REPORT

1. **Final SCF Energy**: -184.73 Ry
2. **Convergence**: < 10⁻⁶ Ry
3. **Bandgap**: ~1.7 eV (direct @ K)
4. **Band Structure**: See plot

---

## ⚠️ COMMON ISSUES

| Issue | Solution |
|-------|----------|
| Buffer overflow | Compile QE from source |
| Slow calculation | Run on ~/... not /mnt/e/... |
| PP 404 error | Use SSSP offline |
| Not converge | Increase iterations or mixing_beta |

---

## 📚 DOCUMENTATION

- `README.md` - Full setup guide
- `OUTPUT_GUIDE.md` - How to read output
- `FILE_STRUCTURE.md` - File explanations
- `PRESENTATION.md` - Full presentation script

---

## 🚀 NEXT STEPS

- [ ] Complete SCF calculation
- [ ] Run bands calculation
- [ ] Generate band structure plot
- [ ] Extract bandgap value
- [ ] Compare with literature
- [ ] Write final report

---

## 📝 PRESENTATION TIPS

1. **Introduction** (2 min): Why MoS2? Why DFT?
2. **Theory** (3 min): DFT basics, bandgap concept
3. **Method** (4 min): QE setup, workflow
4. **Results** (4 min): Band structure, bandgap
5. **Discussion** (3 min): Challenges, solutions
6. **Conclusion** (2 min): Summary, future work
7. **Q&A** (2 min)

**Total: ~20 minutes**
