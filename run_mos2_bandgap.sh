#!/bin/bash
# Automated workflow to calculate bandgap of MoS2 using Quantum ESPRESSO

echo "========================================"
echo "MoS2 Bandgap Calculation with QE"
echo "========================================"

# Create necessary directories
mkdir -p pseudo tmp

# Check if pseudopotentials exist
echo ""
echo "[1/4] Checking pseudopotentials..."
if [ ! -f "pseudo/Mo_pbe_v1.5.uspp.F.UPF" ] || [ ! -f "pseudo/S_pbe_v1.5.uspp.F.UPF" ]; then
    echo "WARNING: Pseudopotentials not found!"
    echo "Please download from: https://www.quantum-espresso.org/pseudopotentials/"
    echo "Required files:"
    echo "  - Mo_pbe_v1.5.uspp.F.UPF"
    echo "  - S_pbe_v1.5.uspp.F.UPF"
    exit 1
fi
echo "Pseudopotentials OK."

# Step 1: SCF calculation
echo ""
echo "[2/4] Running SCF calculation..."
mpirun -np 4 pw.x -in mos2_scf.in > mos2_scf.out
if [ $? -eq 0 ]; then
    echo "SCF calculation completed successfully!"
    grep "convergence" mos2_scf.out | tail -1
else
    echo "SCF calculation FAILED!"
    exit 1
fi

# Step 2: Bands calculation
echo ""
echo "[3/4] Running Bands calculation..."
mpirun -np 4 pw.x -in mos2_bands.in > mos2_bands.out
if [ $? -eq 0 ]; then
    echo "Bands calculation completed successfully!"
else
    echo "Bands calculation FAILED!"
    exit 1
fi

# Step 3: Extract band data
echo ""
echo "[4/4] Extracting band data..."
bands.x < bands_plot.in > bands_plot.out
if [ $? -eq 0 ]; then
    echo "Band data extracted to mos2_bands.dat.gnu"
else
    echo "Band extraction FAILED!"
    exit 1
fi

# Step 4: Plot and extract bandgap
echo ""
echo "[5/5] Plotting band structure..."
python plot_bands.py

echo ""
echo "========================================"
echo "Workflow completed!"
echo "Results:"
echo "  - mos2_scf.out: SCF output"
echo "  - mos2_bands.out: Bands output"
echo "  - mos2_bands.dat.gnu: Band data"
echo "  - mos2_bands.png: Band structure plot"
echo "========================================"
