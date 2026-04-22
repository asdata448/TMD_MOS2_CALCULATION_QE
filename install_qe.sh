#!/bin/bash
# Compile Quantum ESPRESSO 7.5 from source

set -e

echo "=========================================="
echo "QE 7.5 Installation Script"
echo "=========================================="

# Check if in WSL
if ! grep -qi microsoft /proc/version 2>/dev/null; then
    echo "✗ ERROR: This script requires WSL2!"
    exit 1
fi

# Install dependencies
echo ""
echo "[1/4] Installing dependencies..."
sudo apt update
sudo apt install -y build-essential gfortran libopenmpi-dev \
    libblas-dev liblapack-dev fftw3-dev libfftw3-3

# Download QE
echo ""
echo "[2/4] Downloading QE 7.5..."
cd ~
if [ -d "qe-7.5" ]; then
    echo "QE 7.5 already exists, skipping download..."
else
    wget https://github.com/QE-forge/qe/archive/refs/tags/qe-7.5.tar.gz
    tar -xzf qe-7.5.tar.gz
    rm qe-7.5.tar.gz
fi

cd qe-7.5

# Configure
echo ""
echo "[3/4] Configuring QE..."
./configure --enable-openmp --enable-parallel F90=gfortran MPIF90=mpif90

# Compile
echo ""
echo "[4/4] Compiling QE (this takes 15-20 minutes)..."
make pw -j$(nproc)

# Add to PATH
echo ""
echo "Adding QE to PATH..."
echo 'export PATH="$HOME/qe-7.5/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc

echo ""
echo "=========================================="
echo "✓ Installation completed!"
echo ""
echo "Test with:"
echo "  ~/qe-7.5/bin/pw.x --version"
echo "=========================================="
