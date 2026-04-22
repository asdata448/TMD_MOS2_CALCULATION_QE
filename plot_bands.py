#!/usr/bin/env python3
"""
Plot band structure and extract bandgap for MoS2

Usage:
    python3 plot_bands.py

Requirements:
    - numpy
    - matplotlib
    - mos2_bands.dat.gnu (output from bands.x)
"""

import numpy as np
import matplotlib.pyplot as plt
import sys

def load_band_data(filename='mos2_bands.dat.gnu'):
    """Load band data from bands.x output file"""
    try:
        data = np.loadtxt(filename)
        return data
    except FileNotFoundError:
        print(f"ERROR: File '{filename}' not found!")
        print("Run bands.x first:")
        print("  bands.x < bands_plot.in > bands_plot.out")
        sys.exit(1)
    except Exception as e:
        print(f"ERROR loading data: {e}")
        sys.exit(1)

def calculate_bandgap(bands, fermi_level=0.0):
    """
    Calculate bandgap from band data

    Parameters:
    -----------
    bands : list of arrays
        List containing energy values for each band
    fermi_level : float
        Fermi energy reference (default: 0.0)

    Returns:
    --------
    vbm : float
        Valence Band Maximum
    cbm : float
        Conduction Band Minimum
    bandgap : float
        Bandgap = CBM - VBM
    """
    # Find VBM: highest energy below/at Fermi level
    valence_bands = [b for b in bands if np.max(b) <= fermi_level]
    if not valence_bands:
        print("WARNING: No valence bands found below Fermi level!")
        vbm = fermi_level
    else:
        vbm = max([np.max(b) for b in valence_bands])

    # Find CBM: lowest energy above/at Fermi level
    conduction_bands = [b for b in bands if np.min(b) >= fermi_level]
    if not conduction_bands:
        print("WARNING: No conduction bands found above Fermi level!")
        cbm = fermi_level
    else:
        cbm = min([np.min(b) for b in conduction_bands])

    bandgap = cbm - vbm

    return vbm, cbm, bandgap

def plot_band_structure(bands, nk, vbm, cbm, fermi_level=0.0):
    """
    Create band structure plot

    Parameters:
    -----------
    bands : list of arrays
        Band energies
    nk : int
        Number of k-points
    vbm, cbm : float
        Valence and conduction band edges
    fermi_level : float
        Fermi energy reference
    """
    plt.figure(figsize=(10, 6))

    # Plot all bands
    k_points = np.arange(len(bands[0]))
    for band in bands:
        plt.plot(k_points, band, 'b-', linewidth=1.5, alpha=0.8)

    # Mark Fermi level
    plt.axhline(y=fermi_level, color='r', linestyle='--', linewidth=1,
                label='Fermi Level', alpha=0.7)

    # Mark VBM and CBM
    plt.scatter([nk//2], [vbm], color='green', s=100, zorder=5,
                marker='o', label=f'VBM = {vbm:.3f} eV')
    plt.scatter([nk//2], [cbm], color='orange', s=100, zorder=5,
                marker='o', label=f'CBM = {cbm:.3f} eV')

    # Formatting
    plt.ylabel('Energy (eV)', fontsize=12, fontweight='bold')
    plt.xlabel('k-path', fontsize=12, fontweight='bold')
    plt.title('MoS₂ Band Structure (PBE)', fontsize=14, fontweight='bold')
    plt.grid(True, alpha=0.3, linestyle=':')
    plt.legend(loc='best', fontsize=10)

    # Set x-axis labels for high-symmetry points
    # Typical path for hexagonal 2D: Γ-M-K-Γ-K-M
    high_symmetry_points = [0, nk//6, nk//3, nk//2, 2*nk//3, 5*nk//6, nk]
    high_symmetry_labels = ['Γ', 'M', 'K', 'Γ', 'K\'', 'M\'', 'Γ']
    plt.xticks(high_symmetry_points, high_symmetry_labels, fontsize=11)

    # Set y-axis limits around bandgap
    y_min = min(np.min(b) for b in bands) - 0.5
    y_max = max(np.max(b) for b in bands) + 0.5
    plt.ylim(y_min, y_max)

    # Add vertical lines at high-symmetry points
    for x in high_symmetry_points[1:-1]:
        plt.axvline(x=x, color='gray', linestyle=':', alpha=0.5)

    plt.tight_layout()
    plt.savefig('mos2_bands.png', dpi=300, bbox_inches='tight')
    print("\n✓ Band structure saved to: mos2_bands.png")
    plt.show()

def main():
    """Main execution flow"""
    print("="*50)
    print("MoS₂ Band Structure Analysis")
    print("="*50)

    # Load data
    print("\n[1/3] Loading band data...")
    data = load_band_data()

    # Parse data
    nk = int(np.max(data[:, 0]))  # Number of k-points
    nb = int(np.max(data[:, 1]))  # Number of bands

    print(f"  Found {nb} bands with {nk} k-points")

    # Organize by band
    bands = []
    for i in range(1, nb + 1):
        band_data = data[data[:, 1] == i]
        bands.append(band_data[:, 2])

    # Calculate bandgap
    print("\n[2/3] Calculating bandgap...")
    vbm, cbm, bandgap = calculate_bandgap(bands)

    print(f"\n  {'='*40}")
    print(f"  Valence Band Maximum (VBM): {vbm:.4f} eV")
    print(f"  Conduction Band Minimum (CBM): {cbm:.4f} eV")
    print(f"  {'='*40}")
    print(f"  Bandgap: {bandgap:.4f} eV")
    print(f"  {'='*40}")

    # Check if direct or indirect bandgap
    if bandgap > 0:
        if abs(vbm - cbm) < 0.1:
            gap_type = "Direct"
        else:
            gap_type = "Indirect"
        print(f"  Bandgap Type: {gap_type}")

    # Plot
    print("\n[3/3] Plotting band structure...")
    plot_band_structure(bands, nk, vbm, cbm)

    print("\n" + "="*50)
    print("Analysis complete!")
    print("="*50)

if __name__ == "__main__":
    main()
