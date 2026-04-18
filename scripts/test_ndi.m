close all; clear; clc;

% Dosya Listeleri
dosyalarDE = {'.\RPM_1797\Hasar0_0HP_DE_12000ornek.mat'; '.\RPM_1797\Hasar1_0HP_DE_12000ornek.mat'; '.\RPM_1797\Hasar2_0HP_DE_12000ornek.mat'; '.\RPM_1797\Hasar3_0HP_DE_12000ornek.mat'; '.\RPM_1797\Hasar4_0HP_DE_12000ornek.mat'; '.\RPM_1772\Hasar0_1HP_DE_12000ornek.mat'; '.\RPM_1772\Hasar1_1HP_DE_12000ornek.mat'; '.\RPM_1772\Hasar2_1HP_DE_12000ornek.mat'; '.\RPM_1772\Hasar3_1HP_DE_12000ornek.mat'; '.\RPM_1772\Hasar4_1HP_DE_12000ornek.mat'; '.\RPM_1750\Hasar0_2HP_DE_12000ornek.mat'; '.\RPM_1750\Hasar1_2HP_DE_12000ornek.mat'; '.\RPM_1750\Hasar2_2HP_DE_12000ornek.mat'; '.\RPM_1750\Hasar3_2HP_DE_12000ornek.mat'; '.\RPM_1750\Hasar4_2HP_DE_12000ornek.mat'; '.\RPM_1730\Hasar0_3HP_DE_12000ornek.mat'; '.\RPM_1730\Hasar1_3HP_DE_12000ornek.mat'; '.\RPM_1730\Hasar2_3HP_DE_12000ornek.mat'; '.\RPM_1730\Hasar3_3HP_DE_12000ornek.mat'; '.\RPM_1730\Hasar4_3HP_DE_12000ornek.mat'};

% Ayarlar
y_lim_time = [-3.5, 3]; y_lim_freq = [0, 0.2];
bw = 10; harmonics = 3;
bpfi_coeff = 5.415; % Dış bilezik katsayısı

resultsTable = table();
fprintf('Analiz Başlıyor (Fenasal Mod)...\n');

% 1. DÖNGÜ: Temel Değerleri Topla
for i = 1:length(dosyalarDE)
    dosya_yolu = dosyalarDE{i};
    
    tokens = regexp(dosya_yolu, 'RPM_(\d+)', 'tokens');
    rpm = str2double(tokens{1}{1});
    fr = rpm / 60;
    fc = fr * bpfi_coeff;
    
    hasar_token = regexp(dosya_yolu, 'Hasar(\d+)', 'tokens');
    j_level = str2double(hasar_token{1}{1});
    
    % Fonksiyondan verileri çek
    [freq_x, amp_y, rms_v, kurt_v] = load_and_plot(dosya_yolu, y_lim_time, y_lim_freq, j_level, 1, 5);
    
    % NDI Hesapla
    ndi_val = calculate_ndi(freq_x, amp_y, fc, bw, harmonics);
    
    % Tabloya ham verileri ekle
    newRow = table({dosya_yolu}, rpm, j_level, ndi_val, rms_v, kurt_v, ...
        'VariableNames', {'Dosya', 'RPM', 'HasarSeviyesi', 'NDI', 'RMS', 'Kurtosis'});
    resultsTable = [resultsTable; newRow];
end

% 2. AŞAMA: Normalizasyon ve Health Index (HI) Hesabı
unique_rpms = unique(resultsTable.RPM);
resultsTable.Normalized_NDI = zeros(height(resultsTable), 1);
resultsTable.Normalized_RMS = zeros(height(resultsTable), 1);
resultsTable.HealthIndex = zeros(height(resultsTable), 1);

for r = 1:length(unique_rpms)
    current_rpm = unique_rpms(r);
    idx = resultsTable.RPM == current_rpm;
    
    % Bu RPM grubundaki Hasar0 (sağlıklı) referanslarını bul
    base_ndi = resultsTable.NDI(idx & resultsTable.HasarSeviyesi == 0);
    base_rms = resultsTable.RMS(idx & resultsTable.HasarSeviyesi == 0);
    
    % Normalizasyonları yap
    resultsTable.Normalized_NDI(idx) = resultsTable.NDI(idx) / base_ndi;
    resultsTable.Normalized_RMS(idx) = resultsTable.RMS(idx) / base_rms;
    
    % Fenasal Health Index (HI) Hesabı
    % log10(Norm_NDI * Norm_RMS * Kurtosis)
    % Not: Kurtosis zaten boyutsuz olduğu için direkt çarpıma girer
    subset_idx = find(idx);
    for k = 1:length(subset_idx)
        row = subset_idx(k);
        % RMS'in karesini alarak ağır hasarın "HealthIndex"i domine etmesini sağlıyoruz
    norm_rms_sq = resultsTable.Normalized_RMS(row)^2; 
    norm_ndi = resultsTable.Normalized_NDI(row);
    kurt = resultsTable.Kurtosis(row);
    
    % Yeni formül: RMS^2 ile Hasar 4'ü şaha kaldırıyoruz
    resultsTable.HealthIndex(row) = log10(norm_ndi * norm_rms_sq * kurt);
    end
end

% Sonuçları göster
disp(resultsTable);



function [f, P1, rms_val, kurt_val] = load_and_plot(dosya_yolu, y_lim_time, y_lim_freq, row_idx, col_start, total_rows)
    tmp = load(dosya_yolu);
    if isfield(tmp, 'slicedData'), signal = tmp.slicedData;
    else, fields = fieldnames(tmp); signal = tmp.(fields{1}); end
    
    fs = 12000;
    f_low = 2500; f_high = 5500;
    [b, a] = butter(4, [f_low f_high]/(fs/2), 'bandpass'); 
    f_sig = filtfilt(b, a, signal); 
    
    % --- YENİ EKLENEN KISIM ---
    rms_val = rms(f_sig);       % Ham RMS (Filtreli sinyalden)
    kurt_val = kurtosis(f_sig); % Kurtosis (Darbe karakteri)
    % --------------------------

    analytic_signal = hilbert(f_sig); 
    envelope = abs(analytic_signal);
    env_d = envelope - mean(envelope);
    
    L = length(env_d);
    Y = fft(env_d);
    P2 = abs(Y/L);
    P1 = P2(1:L/2+1);
    P1(2:end-1) = 2*P1(2:end-1);
    f = fs*(0:(L/2))/L;    
end