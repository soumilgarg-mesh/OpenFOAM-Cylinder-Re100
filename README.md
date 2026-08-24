# Unsteady Laminar Flow Past a Circular Cylinder (Re=100)

## Overview
This repository contains the numerical setup, mesh generation scripts, and post-processing routines for a transient fluid dynamics investigation of cross-flow past a rigid, two-dimensional circular cylinder at a sub-critical Reynolds number of $Re=100$. 

The simulation utilizes an advanced hybrid structured-unstructured meshing strategy within a 20D circular domain to isolate the natural development of the von Kármán vortex street, successfully eliminating artificial boundary blockage and numerical wake dissipation.

## Workflow & Tools
* **Mesh Generation:** Gmsh (Hybrid structured-unstructured)
* **Solver:** OpenFOAM (`icoFoam` transient incompressible solver)
* **Data Extraction:** OpenFOAM `forceCoeffs` library
* **Post-Processing & Spectral Analysis:** MATLAB R2026a

## Key Methodologies
* **Mesh Architecture:** A core rectangular block ($1.6D \times 1.6D$) with Recombine enforced for high-quality structured quadrilaterals, transitioning to an unstructured triangular far-field.
* **Dissipation Control:** The structured wake zone employs a highly constrained transfinite progression factor of 1.005 across 300 grid nodes to stabilize lift periodicity.
* **2D Constraint:** The 3D OpenFOAM solver matrix was collapsed to 2D via a single-cell extrusion ($Z=0.1D$) with `empty` boundary conditions on lateral planes.

## Results and Validation
Driven purely by natural instability accumulation, the flow symmetry fractured to a steady-state, periodic alternating shedding regime at exactly $t=94.10 s$. 

| Parameter | Present OpenFOAM Output |
| :--- | :--- |
| **Mean Drag** ($\overline{C}_d$) | $1.35058 \pm 0.01181$ |
| **Peak Lift** ($C_{l,peak}$) | $\pm 0.33602$ |
| **Strouhal Number** ($St$) | $0.16632$ |

*Outputs align exceptionally well with established numerical baselines (Liu et al., Choi et al., Mahir & Altaç) for sub-critical flow.*

## Repository Structure
* `case_setup/`: OpenFOAM configuration (`0/`, `constant/`, `system/`).
* `mesh/`: Gmsh `.geo` scripts for domain generation.
* `scripts/`: Custom MATLAB routines for FFT and force history aggregation.
* `assets/`: Full PDF project report and visualized flow contours.