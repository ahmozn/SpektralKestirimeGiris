% --- Ayarlar ---
maskeler = {'*DE_1000ornek.mat', '*FE_1000ornek.mat'};
pencereIsimleri = {'Drive End (DE) Analizi', 'Fan End (FE) Analizi'};
fs = 12000;
xLimit = 0.005; 

% Her tip için özel Y limitleri
yLimP = 2.5;    
yLimR = 2;    
yLimC = 22;    

for m = 1:length(maskeler)
    dosyalar = dir(maskeler{m});
    numFiles = length(dosyalar);
    
    if numFiles == 0
        fprintf('%s için dosya bulunamadı, geçiliyor...\n', maskeler{m});
        continue;
    end
    
    % Her maske için yeni bir figure aç
    figure('Name', pencereIsimleri{m}, 'Color', 'w');
    
    for i = 1:numFiles
        % Veri yükleme
        dataStruct = load(dosyalar(i).name);
        fNames = fieldnames(dataStruct);
        signal = dataStruct.(fNames{1});
        signal = signal - mean(signal);
        
        % --- Kepstrum Hesaplamaları ---
        % Power
        p_ceps = abs(ifft(log(abs(fft(signal)) + eps))).^2;
        % Real
        r_ceps = real(ifft(log(abs(fft(signal)) + eps)));
        % Complex
        spec_c = fft(signal);
        log_spec_c = log(abs(spec_c) + eps) + 1i*unwrap(angle(spec_c));
        c_ceps = real(ifft(log_spec_c));
        
        t_q = (0:length(signal)-1)/fs;
        
        % --- Plotting (Satır: Dosya, Sütun: Tip) ---
        
        % 1. Power
        subplot(numFiles, 3, (i-1)*3 + 1);
        plot(t_q, p_ceps, 'Color', 'r');
        title([dosyalar(i).name, ' (P)'], 'Interpreter', 'none', 'FontSize', 8);
        xlim([0 xLimit]); ylim([0 yLimP]); grid on;
        if i == 1, title('Power Cepstrum'); end % En üste başlık
        
        % 2. Real
        subplot(numFiles, 3, (i-1)*3 + 2);
        plot(t_q, r_ceps, 'Color', 'b');
        xlim([0 xLimit]); ylim([-yLimR yLimR]); grid on;
        if i == 1, title('Real Cepstrum'); end
        
        % 3. Complex
        subplot(numFiles, 3, (i-1)*3 + 3);
        plot(t_q, c_ceps, 'Color', '#77AC30');
        xlim([0 xLimit]); ylim([-yLimC yLimC]); grid on;
        if i == 1, title('Complex Cepstrum'); end
    end
    
    % Pencereyi tam ekran yap
    set(gcf, 'Units', 'Normalized', 'OuterPosition', [0 0 1 1]);
end