# A Variational Approach to Simultaneously Deblurring and Denoising with Application to Image Data

This repository contains the mathematical framework and MATLAB source code for the simultaneous deblurring and denoising of 1-D signals and 2-D images[cite: 1]. The methodology is implemented using a frequency-domain fixed-point iteration derived from Proximal Gradient Splitting[cite: 1].

## Project Overview
- **Author:** Nazmus Sadat[cite: 1]
- **Course:** GEO.21.022 Data Mining (Master in Geomatics)[cite: 1]
- **Institution:** Hochschule Neubrandenburg[cite: 1]

## Core Features
- **Forward Degradation Model:** Simulates Gaussian blur using the Discrete Convolution Theorem alongside additive white Gaussian noise[cite: 1].
- **Isolated Regularization:** Implements $L_1$ denoising via complex soft-thresholding and pure deblurring using Tikhonov regularization[cite: 1].
- **Unified Optimization:** Solves a joint non-smooth cost functional using Proximal Gradient Splitting to bypass $O(N^2)$ matrix operations, achieving high spectral efficiency via $O(N \log N)$ FFT mappings[cite: 1].
- **Validation:** Validated against a 1-D block signal and the 2-D Barbara benchmark image[cite: 1].

## Repository Structure
- `Paper.pdf`: The full academic report containing comprehensive mathematical proofs and derivations[cite: 1].
- `Softthreshold.m`: Complex soft-thresholding proximal operator function[cite: 1].
- `problem1D.m`: Pipeline script executing the 1-D block signal degradation and restoration[cite: 1].
- `problem2D.m`: Implementation script executing the unified proximal loop on 2-D image structures[cite: 1].

## How to Run
1. Ensure `Softthreshold.m` and your target image (e.g., `Barbara.mat`) are placed in your MATLAB path[cite: 1].
2. Execute `problem1D.m` to visualize the 1-D signal pipeline[cite: 1].
3. Execute `problem2D.m` to run the 100-step unified variational loop for 2-D image reconstruction[cite: 1].
