#!/bin/bash
# Run MoS2 bandgap calculation in WSL2

echo "=========================================="
echo "MoS2 Bandgap Calculation - WSL2 Workflow"
echo "=========================================="

# Check if in WSL
if grep -qi microsoft /proc/version 2>/dev/null; then
    echo "✓ Running in WSL environment"
else
    echo "✗ ERROR: Please run this script in WSL2!"
    echo "   Open WSL Ubuntu and run: bash /mnt/e/LAB/TMD-2D-Material-conguyen/QE/run_wsl.sh"
    exit 1
fi

# Install QE if not exists
if ! command -v pw.x &> /dev/null; then
    echo ""
    echo "Installing Quantum ESPRESSO..."
    sudo apt update
    sudo apt install -y quantum-espresso mpi-default-bin python3-matplotlib python3-numpy
fi

# Create directories
mkdir -p tmp

# Check pseudopotentials
if [ ! -f "SSSP_1.3.0_PBE_efficiency/Mo_ONCV_PBE-1.0.oncvpsp.upf" ]; then
    echo ""
    echo "✗ ERROR: Pseudopotentials not found!"
    echo "   Expected: ./SSSP_1.3.0_PBE_efficiency/"
    exit 1
fi

# Run SCF
echo ""
echo "[1/4] Running SCF calculation..."
mpirun -np 4 pw.x -in mos2_scf.in > mos2_scf.out
if [ $? -eq 0 ]; then
    echo "✓ SCF completed"
else
    echo "✗ SCF failed!"
    tail -20 mos2_scf.out
    exit 1
fi

# Run Bands
echo ""
echo "[2/4] Running Bands calculation..."
mpirun -np 4 pw.x -in mos2_bands.in > mos2_bands.out
if [ $? -eq 0 ]; then
    echo "✓ Bands completed"
else
    echo "✗ Bands failed!"
    tail -20 mos2_bands.out
    exit 1
fi

# Extract band data
echo ""
echo "[3/4] Extracting band data..."
bands.x < bands_plot.in > bands_plot.out

# Plot
echo ""
echo "[4/4] Plotting band structure..."
python3 plot_bands.py

echo ""
echo "=========================================="
echo "✓ Workflow completed!"
echo ""
echo "Results:"
echo "  - mos2_bands.png : Band structure plot"
echo "  - Check terminal for bandgap value"
echo "=========================================="
