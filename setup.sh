#!/bin/bash
# MoS2 Bandgap Calculation - Quick Setup Script
# Run this in WSL2 Ubuntu

set -e

echo "=========================================="
echo "MoS2 Bandgap Calculation Setup"
echo "=========================================="

# Check if in WSL
if ! grep -qi microsoft /proc/version 2>/dev/null; then
    echo "✗ ERROR: This script requires WSL2!"
    echo "   Install WSL2 first: wsl --install"
    exit 1
fi

# Check if QE is compiled
if [ ! -f "$HOME/qe-7.5/bin/pw.x" ]; then
    echo ""
    echo "✗ QE not found. Installing..."
    echo ""
    sudo apt update
    sudo apt install -y build-essential gfortran libopenmpi-dev \
        libblas-dev liblapack-dev libfftw3-dev

    if [ ! -d "$HOME/qe-7.5" ]; then
        echo "Copying QE source from Windows..."
        cp -r /mnt/e/LAB/TMD-2D-Material-conguyen/qe-7.5 ~/
    fi

    echo "Compiling QE (this takes 15-20 minutes)..."
    cd ~/qe-7.5
    ./configure --enable-openmp --enable-parallel
    make pw

    echo "✓ QE compiled successfully!"
fi

# Create working directory
echo ""
echo "Setting up working directory..."
mkdir -p ~/mos2_calc/tmp
cd ~/mos2_calc

# Copy files if needed
if [ ! -f "mos2_scf_simple.in" ]; then
    echo "Copying input files..."
    cp /mnt/e/LAB/TMD-2D-Material-conguyen/QE/*.in . 2>/dev/null || true
    cp -r /mnt/e/LAB/TMD-2D-Material-conguyen/QE/SSSP_1.3.0_PBE_efficiency . 2>/dev/null || true
fi

# Create alias for convenience
echo ""
echo "Creating convenience aliases..."
echo 'alias pw="~/qe-7.5/bin/pw.x"' >> ~/.bashrc
echo 'alias bands="~/qe-7.5/bin/bands.x"' >> ~/.bashrc
echo 'alias dos="~/qe-7.5/bin/dos.x"' >> ~/.bashrc

echo ""
echo "=========================================="
echo "✓ Setup completed!"
echo ""
echo "Quick commands:"
echo "  pw -in mos2_scf_simple.in > mos2_scf.out"
echo "  tail -f mos2_scf.out  # Monitor output"
echo ""
echo "For full documentation, see README.md"
echo "=========================================="
