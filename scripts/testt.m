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

for fig_idx = 1:4
    
    for j = 0:4
        idx_de = (fig_idx-1)*5 + j + 1;
        if idx_de <= length(dosyalarDE)
            [freq_x, amp_y]=load_and_plot(dosyalarDE{idx_de}, y_lim_time, y_lim_freq, j, 1, 5);
            %alan_gauss1_curve(freq_x,amp_y,dosyalarDE{idx_de});
        end
    end
    
    for j = 0:3
        idx_fe = (fig_idx-1)*4 + j + 1;
        if idx_fe <= length(dosyalarFE)
            [freq_x, amp_y]=load_and_plot(dosyalarFE{idx_fe}, y_lim_time, y_lim_freq, j, 3, 5);
            alan_gauss1_curve(freq_x,amp_y,dosyalarFE{idx_fe});
        end
    end
end

function [f,P1]=load_and_plot(dosya_yolu, y_lim_time, y_lim_freq, row_idx, col_start, total_rows)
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
end
