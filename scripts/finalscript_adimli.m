% Bandpass + Hilbert + Zarf + FFT (Boş Satır Fix)
close all; clear; clc;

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

y_lim_time = [-3, 3]; 
y_lim_freq = [0, 0.2];
fs = 12000;
satir_sayisi = 5; % Figür başına dosya sayısı
sutun_sayisi = 5; % İşlem adımları

% 20 dosya / 5 satir = 4 Figür
for fig_idx = 1:4
    figure('Units', 'normalized', 'Position', [0.02 0.05 0.96 0.85], 'Color', 'w', ...
           'Name', sprintf('DE Analiz Grubu %d', fig_idx));
    
    for row = 1:satir_sayisi
        % Global dosya indisini hesapla
        idx_de = (fig_idx-1)*satir_sayisi + row;
        
        if idx_de <= length(dosyalarDE)
            % Plotting kısmını doğrudan burada veya fonksiyonda yapabiliriz
            % 'row' bilgisini 1-5 arası gönderiyoruz
            load_and_plot_fix(dosyalarDE{idx_de}, y_lim_time, y_lim_freq, row, fs, satir_sayisi, sutun_sayisi);
        end
    end
end

function load_and_plot_fix(dosya_yolu, y_lim_time, y_lim_freq, current_row, fs, total_rows, total_cols)
    tmp = load(dosya_yolu);
    signal = tmp.slicedData;
    t = (0:length(signal)-1)/fs;
    [~, name, ~] = fileparts(dosya_yolu);

    % Sinyal İşleme Adımları
    f_low = 2500; f_high = 5500;
    [b, a] = butter(4, [f_low f_high]/(fs/2), 'bandpass'); 
    f_sig = filtfilt(b, a, signal); 
    z = hilbert(f_sig); 
    envelope = abs(z);
    env_d = envelope - mean(envelope);
    
    L = length(env_d);
    Y = fft(env_d);
    P2 = abs(Y/L);
    P1 = P2(1:L/2+1);
    P1(2:end-1) = 2*P1(2:end-1);
    f = fs*(0:(L/2))/L;

    % Subplot İndisleme (MATLAB'da indisler 1'den başlar)
    % (Satır - 1) * Toplam Sütun + Sütun_No
    start_idx = (current_row - 1) * total_cols;

    % 1: Ham
    subplot(total_rows, total_cols, start_idx + 1);
    plot(t, signal, 'k'); title(name, 'Interpreter', 'none', 'FontSize', 6);
    ylim(y_lim_time); grid on;

    % 2: Bandpass
    subplot(total_rows, total_cols, start_idx + 2);
    plot(t, f_sig, 'Color', [0 .4 .7]); title('BP Filter', 'FontSize', 7);
    ylim(y_lim_time); grid on;

    % 3: Hilbert (Sanal)
    subplot(total_rows, total_cols, start_idx + 3);
    plot(t, imag(z), 'Color', [0.8 0.4 0]); title('Hilbert (Imag)', 'FontSize', 7);
    ylim(y_lim_time); grid on;

    % 4: Zarf
    subplot(total_rows, total_cols, start_idx + 4);
    plot(t, envelope, 'r'); title('Zarf (Env)', 'FontSize', 7);
    ylim(y_lim_time); grid on;

    % 5: FFT
    subplot(total_rows, total_cols, start_idx + 5);
    plot(f, P1, 'b'); xlim([0 500]); ylim(y_lim_freq); grid on;
    title('FFT', 'FontSize', 7);
    
    if current_row == total_rows, xlabel('Hz'); end
end