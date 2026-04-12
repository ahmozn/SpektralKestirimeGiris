close all;
clear;
clc;

dosyalarDE={'.\RPM_1797\Hasar0_0HP_DE_6000ornek.mat';
    '.\RPM_1797\Hasar1_0HP_DE_6000ornek.mat';
    '.\RPM_1797\Hasar2_0HP_DE_6000ornek.mat';
    '.\RPM_1797\Hasar3_0HP_DE_6000ornek.mat';
    '.\RPM_1772\Hasar0_1HP_DE_6000ornek.mat';
    '.\RPM_1772\Hasar1_1HP_DE_6000ornek.mat';
    '.\RPM_1772\Hasar2_1HP_DE_6000ornek.mat';
    '.\RPM_1772\Hasar3_1HP_DE_6000ornek.mat';
    '.\RPM_1750\Hasar0_2HP_DE_6000ornek.mat';
    '.\RPM_1750\Hasar1_2HP_DE_6000ornek.mat';
    '.\RPM_1750\Hasar2_2HP_DE_6000ornek.mat';
    '.\RPM_1750\Hasar3_2HP_DE_6000ornek.mat';
    '.\RPM_1730\Hasar0_3HP_DE_6000ornek.mat';
    '.\RPM_1730\Hasar1_3HP_DE_6000ornek.mat';
    '.\RPM_1730\Hasar2_3HP_DE_6000ornek.mat';
    '.\RPM_1730\Hasar3_3HP_DE_6000ornek.mat'};
dosyalarFE={'.\RPM_1797\Hasar0_0HP_FE_6000ornek.mat';
    '.\RPM_1797\Hasar1_0HP_FE_6000ornek.mat';
    '.\RPM_1797\Hasar2_0HP_FE_6000ornek.mat';
    '.\RPM_1797\Hasar3_0HP_FE_6000ornek.mat';
    '.\RPM_1772\Hasar0_1HP_FE_6000ornek.mat';
    '.\RPM_1772\Hasar1_1HP_FE_6000ornek.mat';
    '.\RPM_1772\Hasar2_1HP_FE_6000ornek.mat';
    '.\RPM_1772\Hasar3_1HP_FE_6000ornek.mat';
    '.\RPM_1750\Hasar0_2HP_FE_6000ornek.mat';
    '.\RPM_1750\Hasar1_2HP_FE_6000ornek.mat';
    '.\RPM_1750\Hasar2_2HP_FE_6000ornek.mat';
    '.\RPM_1750\Hasar3_2HP_FE_6000ornek.mat';
    '.\RPM_1730\Hasar0_3HP_FE_6000ornek.mat';
    '.\RPM_1730\Hasar1_3HP_FE_6000ornek.mat';
    '.\RPM_1730\Hasar2_3HP_FE_6000ornek.mat';
    '.\RPM_1730\Hasar3_3HP_FE_6000ornek.mat'};
tum_dosyalar = {dosyalarDE{:}, dosyalarFE{:}}; 

% Sabit Scale Ayarları
y_lim_time = [-3.5, 3]; 
y_lim_freq = [0, 0.35];

% 32 dosya var, her figürde 4 DE + 4 FE göstereceğiz. Toplam 4 figür açılacak.
% i döngüsü her seferinde 4'er 4'er atlar (Dosyaları 4'lü paketler halinde işler)
for i = 1:4:16
    figure('Units', 'normalized', 'Position', [0.1 0.1 0.8 0.8], 'Color', 'w', ...
           'Name', sprintf('Grup %d: DE %d-%d ve FE %d-%d', i, i, i+3, i, i+3));
    
    for j = 0:3
        % Mevcut DE ve FE indekslerini bul
        idx_de = i + j;       % DE dosyaları 1-16 arası
        idx_fe = i + j + 16;  % FE dosyaları 17-32 arası
        
        %% --- SOL SÜTUN: DE DOSYALARI ---
        load_and_plot(tum_dosyalar{idx_de}, y_lim_time, y_lim_freq, j, 1);
        
        %% --- SAĞ SÜTUN: FE DOSYALARI ---
        load_and_plot(tum_dosyalar{idx_fe}, y_lim_time, y_lim_freq, j, 3);
    end
end

function load_and_plot(dosya_yolu, y_lim_time, y_lim_freq, row_idx, col_start)
    % 1. Veriyi yükle
    tmp = load(dosya_yolu);
    signal = tmp.slicedData;
    
    % 2. Filtreleme (Hocanın "Band genişliğini uygun seç" dediği yer)
    % CWRU için genelde rezonans 2.5k-5.5k arasıdır.
    fs = 12000;
    t = (0:length(signal)-1)/fs;
    f_low = 2500; f_high = 5500;
    
    % Butterworth filtre (Hocanın istediği BPF adımı)
    [b, a] = butter(4, [f_low f_high]/(fs/2), 'bandpass'); 
    f_sig = filtfilt(b, a, signal); % Faz kaymasını önlemek için filtfilt
    
    % 3. Hilbert Dönüşümü & Zarf Çıkarma (Hocanın vurguladığı kritik adım)
    % Hilbert sinyalin analitik halini (karmaşık sayı) verir. 
    % abs() ise bu analitik sinyalin "modülünü" yani zarfını (envelope) alır.
    analytic_signal = hilbert(f_sig); 
    envelope = abs(analytic_signal);
    
    % DC bileşeni temizle (Hoca spektrumda arıza frekanslarını net görmek istiyor)
    env_d = envelope - mean(envelope);
    
    % 4. FFT (Genlik Spektrumu)
    L = length(env_d);
    Y = fft(env_d);
    P2 = abs(Y/L);
    P1 = P2(1:L/2+1);
    P1(2:end-1) = 2*P1(2:end-1);
    f = fs*(0:(L/2))/L;

    %% --- HOCANIN İSTEDİĞİ ARIZA FREKANSI ANALİZİ ---
    % Spektrumdaki en büyük pik, doğrudan arıza frekansına (BPFO, BPFI vb.) işaret eder.
    freq_range = (f > 10 & f < 500); 
    [max_peak, peak_idx] = max(P1(freq_range));
    f_subset = f(freq_range);
    detected_freq = f_subset(peak_idx); % Tespit edilen arıza frekansı
    
    % SNR ve Kurtosis hesaplamaları (Makaleyi destekleyecek ek metrikler)
    avg_noise = mean(P1(freq_range));
    snr_idx = max_peak / avg_noise;
    kurt_val = kurtosis(env_d);
    rms_val = rms(env_d);
    %% ----------------------------------------------

    [~, name, ~] = fileparts(dosya_yolu);

    % 5. Görselleştirme (Hocanın istediği Zaman-Zarf ve Spektrum ikilisi)
    subplot(4, 4, row_idx*4 + col_start);
    plot(t, signal, 'Color', [0.8 0.8 0.8]); hold on;
    plot(t, envelope, 'r', 'LineWidth', 0.8);
    title({name, sprintf('Freq: %.1f Hz | Kurt: %.2f', detected_freq, kurt_val)}, ...
          'Interpreter', 'none', 'FontSize', 7);
    ylim(y_lim_time); grid on;

    subplot(4, 4, row_idx*4 + col_start + 1);
    plot(f, P1, 'b');
    xlim([0 500]); ylim(y_lim_freq); grid on;
    % Makale için "Arıza Frekansı" vurgusu
    title(sprintf('Arıza Pik: %.3f', max_peak), 'FontSize', 7);
    if row_idx == 3, xlabel('Frekans (Hz)'); end
end