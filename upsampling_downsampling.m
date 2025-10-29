close all; clear; clc;

%% -----------------------------------------------------
%% Part A: Downsampling by 2 (real frequencies, Hz)
%% -----------------------------------------------------
fs = 8000;              % sampling rate [Hz]
Ts = 1/fs;              % sampling period [s]
N  = 4096;              % FFT length (for smooth spectra)
t  = (0:N-1) * Ts;      % time vector

% Input tone that aliases after /2 (0.35*fs = 2800 Hz)
f0 = 0.35 * fs;
x  = cos(2*pi*f0*t);

% Downsample by M = 2
M   = 2;
y   = x(1:M:end);       % keep every 2nd sample
fs_y = fs / M;          % new sampling rate [Hz]
Ty   = 1 / fs_y;        % new sampling period [s]

% Zero-pad y to length N for equal-length FFT comparison
yZ = zeros(1, N);
yZ(1:length(y)) = y;

% -----------------------------------------------------
% Compute spectra (fftshifted for correct frequency axis)
% -----------------------------------------------------
X = fftshift(fft(x, N));       % original spectrum
Y = fftshift(fft(yZ, N));      % downsampled spectrum
fx = linspace(-fs/2, fs/2, N); % frequency axis (Hz)
fy = linspace(-fs_y/2, fs_y/2, N); % downsampled frequency axis (Hz)

% -----------------------------------------------------
% Plot spectra (to match the video)
% -----------------------------------------------------
figure('Color','w');
subplot(2,1,1);
plot(fx, abs(X), 'LineWidth', 1.2);
grid on;
title('|X(f)| (original)');
xlabel('Frequency f [Hz]');
ylabel('Magnitude');

subplot(2,1,2);
plot(fy, abs(Y), 'LineWidth', 1.2);
grid on;
title(sprintf('|Y(f)| after downsample by M=%d (fs -> %.0f Hz)', M, fs_y));
xlabel('Frequency f [Hz]');
ylabel('Magnitude');

% -----------------------------------------------------
% Time-domain view (first few samples)
% -----------------------------------------------------
figure('Color', 'w');
subplot(2,1,1);
stem(t(1:41), x(1:41), 'filled'); grid on;
title('x[n] (first 41 samples)');
xlabel('Time [s]'); ylabel('Amplitude');

subplot(2,1,2);
ty = (0:length(y)-1) * Ty;
stem(ty(1:21), y(1:21), 'filled'); grid on;
title('y[n] = x[2n] (first 21 samples)');
xlabel('Time [s]'); ylabel('Amplitude');

%% Part B: Upsampling by 3 (real frequencies, Hz)
clearvars -except fs fs_y Ts Ty N M fx fy X Y x y;
close all; clc;

% -----------------------------------------------------
% Parameters
% -----------------------------------------------------
fs = 8000;              % original sampling rate [Hz]
Ts = 1/fs;              % sampling period [s]
N  = 4096;              % FFT length
t  = (0:N-1) * Ts;      % time vector

% -----------------------------------------------------
% Tone that shows clear images after upsampling
% -----------------------------------------------------
f0 = 0.15 * fs;         % e.g., 1200 Hz for fs = 8 kHz
x  = cos(2*pi*f0*t);

% -----------------------------------------------------
% Upsample by L = 3 (zero insertion)
% -----------------------------------------------------
L  = 3;
xu = zeros(1, L * length(x)); 
xu(1:L:end) = x;
fs_u = L * fs;          % new sampling rate [Hz]
Tu   = 1 / fs_u;        % new sampling period [s]
Nu   = L * N;           % FFT length (multiple of L)

% -----------------------------------------------------
% Spectra and frequency axes in Hz
% -----------------------------------------------------
X  = fftshift(fft(x, N));
Xu = fftshift(fft(xu, Nu));
fx = linspace(-fs/2, fs/2, N);
fu = linspace(-fs_u/2, fs_u/2, Nu);

% -----------------------------------------------------
% Plot spectra
% -----------------------------------------------------
figure('Color', 'w');
subplot(2,1,1);
plot(fx, abs(X), 'LineWidth', 1.2); grid on;
title('|X(f)| (original)');
xlabel('Frequency f [Hz]'); ylabel('Magnitude');

subplot(2,1,2);
plot(fu, abs(Xu), 'LineWidth', 1.2); grid on;
title(sprintf('|X_{\\uparrow}(f)| after upsample by L=%d (fs -> %.0f Hz)', L, fs_u));
xlabel('Frequency f [Hz]'); ylabel('Magnitude');

% -----------------------------------------------------
% Time-domain view (first few samples)
% -----------------------------------------------------
figure('Color', 'w');
subplot(2,1,1);
stem(t(1:25), x(1:25), 'filled'); grid on;
title('x[n] (first 25 samples)');
xlabel('Time [s]'); ylabel('Amplitude');

subplot(2,1,2);
tu = (0:length(xu)-1) * Tu;
stem(tu(1:25), xu(1:25), 'filled'); grid on;
title('x_{\\uparrow}[n] (zero-inserted, first 25 samples)');
xlabel('Time [s]'); ylabel('Amplitude');

