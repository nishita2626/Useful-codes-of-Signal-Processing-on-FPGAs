clear; clc; close all;

%% Params
Fs = 60e6;           % sample rate -> Nyquist = 30 MHz
T  = 20e-6;          % chirp duration
t  = 0:1/Fs:T-1/Fs;  % time grid
f1 = 10e6; f2 = 20e6; % real chirp 10→20 MHz
fLO = 15e6;          % real LO -> diff: -5..+5, sum: 25..35
M  = 2;              % decimate by 2 -> new Fs2 = 30 MHz
Nfft = 8192;
f_xlim = [-40 40];   % same x-limits on stage plots

%% Helper: spectrum in MHz (Hann window, dB)
spec = @(sig, Fsample) deal( ...
    linspace(-Fsample/2, Fsample/2, Nfft)/1e6, ...
    20*log10(abs(fftshift(fft(sig(:).*hann(numel(sig)), Nfft))) + 1e-12) );

%% 1) Build signal → mix → LPF → /2
x     = chirp(t, f1, T, f2, 'linear');   % original 10..20 MHz (real)
lo    = cos(2*pi*fLO*t);                 % real LO @ 15 MHz
y_mix = x .* lo;                         % sum 25..35, diff -5..+5 (real)

N  = 96;                % anti-alias LPF (keep -5..+5)
Fc = 8e6;               % Hamming LPF cutoff ≈ 8 MHz
b  = fir1(N, Fc/(Fs/2)); % Hamming FIR coefficients
y_lp = filter(b, 1, y_mix); % filtered (real)

y_ds = y_lp(1:M:end); % downsample by 2
Fs2 = Fs/M; % 30 MHz

%% Stage spectra (simple 2x2)
[fx, XdB] = spec(x,  Fs);
[fm, MdB] = spec(y_mix, Fs);
[ff, LdB] = spec(y_lp,  Fs);
[fd, DdB] = spec(y_ds, Fs2);

figure('Color','w','Position',[70 70 1020 740]);
subplot(2,2,1); plot(fx, XdB); grid on; xlim(f_xlim);
title('(1) Original chirp (10–20 MHz)'); 
xlabel('Frequency (MHz)'); ylabel('Mag (dB)');

subplot(2,2,2); plot(fm, MdB); grid on; xlim(f_xlim);
title('(2) After mixing @ 15 MHz (real)');
xlabel('Frequency (MHz)'); ylabel('Mag (dB)');

subplot(2,2,3); plot(ff, LdB); grid on; xlim(f_xlim);
title('(3) After LPF (keep –5..+5)');
xlabel('Frequency (MHz)'); ylabel('Mag (dB)');

subplot(2,2,4); plot(fd, DdB); grid on; xlim(f_xlim);
title('(4) After /2 (Fs2 = 30 MHz)');
xlabel('Frequency (MHz)'); ylabel('Mag (dB)');

%% *** EXTRA: Compare on original-Fs axis (should be –10..+10 MHz) ***
[ff0, Ypre_dB]  = spec(y_lp,  Fs);    % pre-decimation at Fs
[fd2, Ypost_dB] = spec(y_ds, Fs2);    % post-decimation at Fs2

fd2_on_Fs      = fd2 * M;             % map to original Fs axis (×M)
Ypost_on_Fs_dB = Ypost_dB - 6;        % amplitude halves → ~–6 dB

figure('Color','w','Position',[120 120 900 380]);
plot(ff0, Ypre_dB, 'LineWidth',1.2); hold on; grid on;
plot(fd2_on_Fs, Ypost_on_Fs_dB, '--','LineWidth',1.2);
xline([-10 10], ':k');                % expected –10..+10 MHz on original-Fs axis
xlim([-20 20]);
xlabel('Frequency (MHz, referenced to original Fs = 60 MHz)');
ylabel('Magnitude (dB)');
title('Downsampling by 2: band maps from [–5..+5] @Fs/2 to [–10..+10] @Fs');
legend('Before decimation (after LPF)', ...
       'After decimation (mapped to original Fs, –6 dB)', ...
       'Location','south');

