%% CWRU Veri Analizi (Ham -> Spektrum -> Kepstrum)
load('Normal_0.mat'); % Dosya adını buraya yaz
signal = X097_DE_time; % Değişken adını kontrol et (DE: Drive End)
fs = 12000; % CWRU örnekleme frekansı genelde 12k'dır
L = length(signal);

% 1. Ham İşaret ve Zaman Ekseni (Hocanın "zamana çevir" dediği kısım)
t = (0:L-1)/fs; % Örnek sayısını saniyeye çevirdik

figure;
subplot(3,1,1);
plot(t(5000:5999), signal(5000:5999)); % İlk 1000 örneği çizdir (daha net görünür)
title('Ham İşaret (Time Domain)');
xlabel('Zaman (s)'); ylabel('Genlik');
grid on;

% 2. Genlik Spektrumu (Amplitude Spectrum)
Y = fft(signal);
P2 = abs(Y/L); % Çift taraflı spektrum
P1 = P2(1:L/2+1); % Tek taraflı spektrum
P1(2:end-1) = 2*P1(2:end-1);
f = fs*(0:(L/2))/L;

subplot(3,1,2);
plot(f, P1);
title('Genlik Spektrumu (Frekans Domain)');
xlabel('Frekans (Hz)'); ylabel('|P1(f)|');
grid on;

% 3. Kepstrum Analizi (Spektrumun Spektrumu)
% Formül: IFFT(log(abs(FFT(x))))
c = rceps(signal); % MATLAB Signal Processing Toolbox varsa direkt bu
% Alternatif manuel: c = real(ifft(log(abs(fft(signal)) + eps)));

quefrency = (0:length(c)-1)/fs;

subplot(3,1,3);
plot(quefrency(2:500), c(2:500)); % İlk pikleri görmek için zoom (quefrency > 0)
title('Kepstrum Analizi');
xlabel('Quefrency (s)'); ylabel('Genlik');
grid on;