clear all; clc; close all;

%% 1. Load and Setup 2D Image
load Barbara.mat
f = double(cdata(:,:,1)); % Extract 2D grid

[rows, cols] = size(f);
N = rows; % Assuming square image for simple grid mapping

% Create a coordinate grid centered at 0 for the Gaussian blur
[X, Y] = meshgrid(-N/2 : N/2-1, -N/2 : N/2-1);

%using -N/2 to N/2-1, we put the $(0,0)$ origin exactly at the center of the grid. This ensures that when we apply the Gaussian formula next, the peak of the blur sits perfectly in the middle.

%% 2. Generate 2D Gaussian Blur Kernel & Noise
s = 2.0; % Width of image blur, Sets the standard deviation ($\sigma = 2.0$) for our Gaussian distribution.
g_spatial = exp(-(X.^2 + Y.^2)./(2*s^2));  %This generates the unnormalized 2D Gaussian
g_spatial = g_spatial ./ sum(g_spatial(:)); % Normalize kernel

% Transform kernel to Fourier Domain and apply fftshift to align with image FFT
Fg = fft2(fftshift(g_spatial)); %Converts the spatial blur kernel into the frequency domain.

% Simulate Forward Degradation: y = Kx + noise
Ff = fft2(f);
y_blur = real(ifft2(Ff .* Fg)); % Blurring step

% Add noise
eps_noise = randn(size(f));
noise_level = 15;
y = y_blur + noise_level * eps_noise; % This is our dirty observation "y" , Combines the blurred image and the scaled noise matrix together.

figure(1)
subplot(1,2,1); imagesc(f); colormap gray; axis image; title('Original Clean Image (x)');
subplot(1,2,2); imagesc(y); colormap gray; axis image; title('Degraded Input Image (y)');

%% 3. Setup Iteration Parameters 
Fy = fft2(y);           % \hat{y}, Converts dirty, noisy, blurred observation image y into the Fourier Domain.
Fg_conj = conj(Fg);     % \bar{\hat{g}}, Computes the complex conjugate of the Fourier-transformed blur kernel.
Fg_mag2 = abs(Fg).^2;   % |\hat{g}|^2 , Calculates the squared magnitude (or intensity) of each frequency component in the blur kernel.

% Hyperparameters
alpha = 0.005;          % Tikhonov parameter, Controls the strength of the Tikhonov regularization
gamma = 2500;           % Denoising parameter (lambda threshold scale)

% Choose step size C such that C > |\hat{g}_k|^2 + \alpha for all k
C = max(Fg_mag2(:)) + alpha + 0.1; % calculates the "Lipschitz constant" or step size parameter

% Initialize our guess: start with the noisy/blurred image in Fourier Domain
Fx_n = Fy;              % \hat{x}^n at iteration n=0 , Sets up starting guess for the clean image

num_iterations = 100;    % Number of loop repetitions

%% 4. The Unified Iteration Loop
for n = 1:num_iterations  %Starts the loop. The variable n is our counter, which will increment from 1 up to 100.

    % Expressing the professor's fraction inside the bracket:
    % Numerator: \hat{y} * \bar{\hat{g}} + C * \hat{x}^n - (|\hat{g}|^2 + \alpha) * \hat{x}^n
    numerator = Fy .* Fg_conj + C .* Fx_n - (Fg_mag2 + alpha) .* Fx_n;

    bracket_expression = numerator ./ C; %Calculates the numerator of the gradient update step. This single line handles three distinct mathematical forces simultaneously:

    % Pass the updated step through your professor's Soft-Thresholding function
    Fx_n = Softthreshold(bracket_expression, gamma); % This is the Proximal Mapping step

    % Optional: Track progress dynamically every 20 steps
    if mod(n, 20) == 0
        fprintf('Completed iteration %d/%d...\n', n, num_iterations);
    end
end

% Reconstruct final image from recovered Fourier coefficients
f_recovered = real(ifft2(Fx_n));

%% 5. Display the Final Restoration Result
figure(2)
subplot(1,2,1); imagesc(y); colormap gray; axis image; 
title('Degraded (Blurred + Noisy)');
subplot(1,2,2); imagesc(f_recovered); colormap gray; axis image; 
title(sprintf('Restored Image (Loop Steps: %d)', num_iterations));