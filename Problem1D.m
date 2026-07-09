clear all; clc; close all;

%% 1. Setup Original Signal
N = 1024;
t = (0:N-1)./N;
f = double(and(t>0.2, t<0.5));

figure(1)
plot(t, f, 'LineWidth', 1.5)
title('Original Clean Block Signal')
grid on;

%% 2. TASK A: Implement Blur and Noise
s = 0.05;
g = exp(-((t-0.5)./s).^2);
S = sum(g)./N;
g = g./S; % Normalize the kernel

figure(2)
plot(t, g, 'LineWidth', 1.5)
title('Gaussian Blur Kernel (Centered)')
grid on;

% Perform forward blurring using Convolution Theorem
Ff = fft(f);
Fg = fft(g);
fg = fftshift(ifft(Ff.*Fg))./N; 

figure(3)
plot(t, fg, 'LineWidth', 1.5)
title('Blurred Signal (No Noise)')
grid on;

% Add random Gaussian noise
noise = randn(size(fg));
eps = 0.3;
fg_noise = fg + eps*noise;

figure(4)
plot(t, fg_noise)
title('Degraded Signal (Blurred + Noisy)')
grid on;

%% 3. TASK B: Deblurr and Denoise (The Solution)
Ffg_noise = fft(fg_noise);

figure(5)
subplot(2,2,1)
plot(abs(Ffg_noise))
title('Noisy Fourier Coefficients')
grid on;

% Apply your professor's complex Soft-Thresholding function
lambda = 20; 
Ffg_denoise = Softthreshold(Ffg_noise, lambda);

subplot(2,2,2)
plot(abs(Ffg_denoise))
title('Denoised Fourier Coefficients')
grid on;

% Reconstruct the denoised (but still blurred) signal
fg_denoise = real(ifft(Ffg_denoise));

subplot(2,2,3)
plot(t, fg_denoise)
title('Denoised Time Signal')
grid on;

% Apply Tikhonov Deblurring Formula (Page 12, Formula 2 modified)
alpha = 0.01;
Ffg_denoise_deblurr = Ffg_denoise .* conj(Fg) ./ (abs(Fg).^2 + alpha) .* N;

% Transform back and center using fftshift
fg_denoise_deblurr = real(fftshift((ifft(Ffg_denoise_deblurr))));

% Final Comparison Plot
subplot(2,2,4)
plot(t, fg_denoise, 'g', 'LineWidth', 1); hold on;
plot(t, fg_denoise_deblurr, 'b', 'LineWidth', 1.5);
plot(t, f, 'r--', 'LineWidth', 1.5);
title('Final Restoration Comparison')
legend('Denoised Only', 'Denoised + Deblurred', 'Original Target')
grid on;