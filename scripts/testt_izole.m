close all; clear; clc;

dosyalarDE={'.\RPM_1797\Hasar0_0HP_DE_12000ornek.mat';
    '.\RPM_1797\Hasar1_0HP_DE_12000ornek.mat';
    '.\RPM_1797\Hasar2_0HP_DE_12000ornek.mat';
    '.\RPM_1797\Hasar3_0HP_DE_12000ornek.mat';
    '.\RPM_1797\Hasar4_0HP_DE_12000ornek.mat';
    '.\RPM_1730\Hasar0_3HP_DE_12000ornek.mat';
    '.\RPM_1730\Hasar1_3HP_DE_12000ornek.mat';
    '.\RPM_1730\Hasar2_3HP_DE_12000ornek.mat';
    '.\RPM_1730\Hasar3_3HP_DE_12000ornek.mat';
    '.\RPM_1730\Hasar4_3HP_DE_12000ornek.mat'};

y_lim_time = [-3.5, 3]; 
y_lim_freq = [0, 0.2];
fs = 12000;

% 10 dosya var, 2 figür x 5 satır = Tam oturuyor.
for fig_idx = 1:2
    figure('Units', 'normalized', 'Position', [0.1 0.05 0.8 0.85], ...
           'Color', 'w', 'Name', sprintf('Grup %d', fig_idx));
    
    for row = 1:5
        idx = (fig_idx-1)*5 + row; 
        if idx <= length(dosyalarDE)
            % Sol ve sağ subplotları oluşturur, veriyi döndürür
            [freq_x, amp_y] = load_and_plot(dosyalarDE{idx}, y_lim_time, y_lim_freq, row, fs);
            
            % Sağdaki subplot hala aktif, üstüne fit'i bindir
            [~, d_name, ~] = fileparts(dosyalarDE{idx});
            curve_exp2_alan(freq_x, amp_y, d_name);
        end
    end
end

function [f, P1] = load_and_plot(dosya_yolu, y_lim_time, y_lim_freq, row_idx, fs)
    tmp = load(dosya_yolu);
    signal = tmp.slicedData;
    [~, name, ~] = fileparts(dosya_yolu);
    
    % Band-pass + Hilbert + Zarf
    f_low = 2500; f_high = 5500;
    [b, a] = butter(4, [f_low f_high]/(fs/2), 'bandpass'); 
    f_sig = filtfilt(b, a, signal); 
    envelope = abs(hilbert(f_sig));
    env_d = envelope - mean(envelope);
    
    % FFT Hesaplama
    L = length(env_d);
    Y = fft(env_d);
    P2 = abs(Y/L);
    P1 = P2(1:L/2+1);
    P1(2:end-1) = 2*P1(2:end-1);
    f = fs*(0:(L/2))/L;

    % --- GÖRSELLEŞTİRME ---
    % Sol Sütun: Artık bu da Spektrum (Ham FFT veya Zarf)
    subplot(5, 2, (row_idx-1)*2 + 1);
    plot(f, P1, 'k'); % Siyah renkte ham spektrum
    title(name, 'Interpreter', 'none', 'FontSize', 7);
    xlim([0 3000]); ylim([0 0.03]); grid on;
    
    % Sağ Sütun: Fit için gri zemin
    subplot(5, 2, (row_idx-1)*2 + 2);
    plot(f, P1, 'Color', [0.7 0.7 0.7]); 
    xlim([0 3000]); ylim([0 0.03]); grid on;
    title('Exp2 Fit Overlay', 'FontSize', 7);
end