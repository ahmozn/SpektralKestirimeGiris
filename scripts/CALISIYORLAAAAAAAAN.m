close all;
clear;
clc;

dosyalarDE={'.\RPM_1797\Hasar0_0HP_DE_12000ornek.mat';
    '.\RPM_1797\Hasar1_0HP_DE_12000ornek.mat';
    '.\RPM_1797\Hasar2_0HP_DE_12000ornek.mat';
    '.\RPM_1797\Hasar3_0HP_DE_12000ornek.mat';
    '.\RPM_1797\Hasar4_0HP_DE_12000ornek.mat';
    '.\RPM_1772\Hasar0_1HP_DE_12000ornek.mat';
    '.\RPM_1772\Hasar1_1HP_DE_12000ornek.mat';
    '.\RPM_1772\Hasar2_1HP_DE_12000ornek.mat';
    '.\RPM_1772\Hasar3_1HP_DE_12000ornek.mat';
    '.\RPM_1772\Hasar4_1HP_DE_12000ornek.mat';
    '.\RPM_1750\Hasar0_2HP_DE_12000ornek.mat';
    '.\RPM_1750\Hasar1_2HP_DE_12000ornek.mat';
    '.\RPM_1750\Hasar2_2HP_DE_12000ornek.mat';
    '.\RPM_1750\Hasar3_2HP_DE_12000ornek.mat';
    '.\RPM_1750\Hasar4_2HP_DE_12000ornek.mat';
    '.\RPM_1730\Hasar0_3HP_DE_12000ornek.mat';
    '.\RPM_1730\Hasar1_3HP_DE_12000ornek.mat';
    '.\RPM_1730\Hasar2_3HP_DE_12000ornek.mat';
    '.\RPM_1730\Hasar3_3HP_DE_12000ornek.mat';
    '.\RPM_1730\Hasar4_3HP_DE_12000ornek.mat'};

dosyalarFE={'.\RPM_1797\Hasar0_0HP_FE_12000ornek.mat';
    '.\RPM_1797\Hasar1_0HP_FE_12000ornek.mat';
    '.\RPM_1797\Hasar2_0HP_FE_12000ornek.mat';
    '.\RPM_1797\Hasar3_0HP_FE_12000ornek.mat';
    '.\RPM_1772\Hasar0_1HP_FE_12000ornek.mat';
    '.\RPM_1772\Hasar1_1HP_FE_12000ornek.mat';
    '.\RPM_1772\Hasar2_1HP_FE_12000ornek.mat';
    '.\RPM_1772\Hasar3_1HP_FE_12000ornek.mat';
    '.\RPM_1750\Hasar0_2HP_FE_12000ornek.mat';
    '.\RPM_1750\Hasar1_2HP_FE_12000ornek.mat';
    '.\RPM_1750\Hasar2_2HP_FE_12000ornek.mat';
    '.\RPM_1750\Hasar3_2HP_FE_12000ornek.mat';
    '.\RPM_1730\Hasar0_3HP_FE_12000ornek.mat';
    '.\RPM_1730\Hasar1_3HP_FE_12000ornek.mat';
    '.\RPM_1730\Hasar2_3HP_FE_12000ornek.mat';
    '.\RPM_1730\Hasar3_3HP_FE_12000ornek.mat'};

tum_dosyalar = {dosyalarDE{:}, dosyalarFE{:}}; 

% Sabit Scale Ayarları
y_lim_time = [-3.5, 3]; 
y_lim_freq = [0, 0.2];

% 32 dosya var, her figürde 4 DE + 4 FE göstereceğiz. Toplam 4 figür açılacak.
for i = 1:5:20
    figure('Units', 'normalized', 'Position', [0.1 0.05 0.8 0.85], 'Color', 'w', ...
           'Name', sprintf('Grup %d', ceil(i/5)));
    
    for j = 0:4
        idx_de = i + j;       
        idx_fe = i + j + 20; % FE dosyaları 21. indisten başlıyor 
        
        %% --- SOL SÜTUNLAR: DE DOSYALARI ---
        if idx_de <= 20
            load_and_plot(tum_dosyalar{idx_de}, y_lim_time, y_lim_freq, j, 1, 5);
        end
        
        %% --- SAĞ SÜTUNLAR: FE DOSYALARI ---
        % FE listesi 16 tane olduğu için taşma kontrolü
        if idx_fe <= length(tum_dosyalar)
            load_and_plot(tum_dosyalar{idx_fe}, y_lim_time, y_lim_freq, j, 3, 5);
        end
    end
end

function load_and_plot(dosya_yolu, y_lim_time, y_lim_freq, row_idx, col_start, total_rows)
    % 1. Veriyi yükle
    tmp = load(dosya_yolu);
    signal = tmp.slicedData;
    
    % 2. Filtreleme (Band-pass)
    fs = 12000;
    t = (0:length(signal)-1)/fs;
    f_low = 2500; f_high = 5500;
    
    [b, a] = butter(4, [f_low f_high]/(fs/2), 'bandpass'); 
    f_sig = filtfilt(b, a, signal); 
    
    % 3. Hilbert Dönüşümü & Zarf
    analytic_signal = hilbert(f_sig); 
    envelope = abs(analytic_signal);
    env_d = envelope - mean(envelope);
    
    % 4. FFT (Genlik Spektrumu)
    L = length(env_d);
    Y = fft(env_d);
    P2 = abs(Y/L);
    P1 = P2(1:L/2+1);
    P1(2:end-1) = 2*P1(2:end-1);
    f = fs*(0:(L/2))/L;

    %% --- HASAR FREKANSI VE SPEKTRAL ENERJİ ANALİZİ ---
    % a) Arıza frekansı tespiti (Pik noktası)
    freq_range = (f > 10 & f < 500); 
    [max_peak, peak_idx] = max(P1(freq_range));
    f_subset = f(freq_range);
    detected_freq = f_subset(peak_idx); 
    
    % b) Eğri altında kalan alan (SADECE 0 - 150 Hz ARASI)
    %area_range = (f >= 100 & f <= 140); % Nokta atışı güncellediğimiz yer
    %area_range = (f >= 168 & f <= 240); % Nokta atışı güncellediğimiz yer
    %area_range = (f >= 20 & f <= 150); % Nokta atışı güncellediğimiz yer
    area_range = (f >= 20 & f <= 154); % FINE
    spectral_area = trapz(f(area_range), P1(area_range));
    
    % c) Destekleyici metrikler
    avg_noise = mean(P1(freq_range));
    snr_idx = max_peak / avg_noise;
    kurt_val = kurtosis(env_d);
    %% ----------------------------------------------

    [~, name, ~] = fileparts(dosya_yolu);
    
    % 5. Görselleştirme (Zaman Serisi)
    % 5x4 düzende (total_rows * 4) formülü ile slot belirlenir
    subplot(total_rows, 4, row_idx*4 + col_start);
    plot(t, signal, 'Color', [0.8 0.8 0.8]); hold on;
    plot(t, envelope, 'r', 'LineWidth', 0.8);
    title({name, sprintf('Freq: %.1f Hz', detected_freq)}, ...
          'Interpreter', 'none', 'FontSize', 7);
    ylim(y_lim_time); grid on;
    
    % 6. Zarf Spektrumu
    subplot(total_rows, 4, row_idx*4 + col_start + 1);
    plot(f, P1, 'b');
    xlim([0 500]); 
    ylim(y_lim_freq); grid on;
    
    title(sprintf('Alan(20-154Hz): %.3f', spectral_area), 'FontSize', 7);
    if row_idx == total_rows - 1, xlabel('Hz'); end
end