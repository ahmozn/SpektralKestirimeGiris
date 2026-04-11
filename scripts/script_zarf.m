% --- Ayarlar ---
anaKlasor='RPM_1797';
maskeler = {'*0HP_DE_1000ornek.mat', '*0HP_FE_1000ornek.mat'};
pencereIsimleri = {'Drive End (DE) Envelope Analizi', 'Fan End (FE) Envelope Analizi'};
fs = 12000;

% --- Manuel Limitler ve Filtre Ayarları ---
bpLow = 2000;       % Band-pass alt limit (Hasar rezonansı arama)
bpHigh = 5000;      % Band-pass üst limit
yLimEnv = 0.25;     % Zarf spektrumu Y ekseni üst limiti
xFreqLimit = 2000;   % Zarf spektrumu X ekseni (Arıza frekansları 0-500Hz arasıdır)

for m = 1:length(maskeler)
    dosyaYolu = fullfile(anaKlasor, maskeler{m});
    dosyalar = dir(dosyaYolu);
    numFiles = length(dosyalar);
    if numFiles == 0, continue; end
    
    fig = figure('Name', pencereIsimleri{m}, 'Color', 'w');
    ax_list = []; % Eksenleri toplamak için
    
    for i = 1:numFiles
        % Veri yükleme
        dataStruct = load(dosyalar(i).name);
        fNames = fieldnames(dataStruct);
        signal = dataStruct.(fNames{1});
        signal = signal - mean(signal); 
        
        % 1. Band-Pass Filtre (Rezonans bölgesini ayıkla)
        [b, a] = butter(4, [bpLow bpHigh]/(fs/2), 'bandpass');
        filtSignal = filter(b, a, signal);
        
        % 2. Hilbert ile Zarf (Envelope) Çıkarma
        envelope = abs(hilbert(filtSignal));
        envelope = envelope - mean(envelope); % DC offset'i siktir et
        
        % 3. Zarfın FFT'si
        L = length(envelope);
        X_env = fft(envelope);
        mag_env = abs(X_env(1:floor(L/2)+1)) * (2/L);
        f_env = (0:floor(L/2)) * (fs/L);

        % ... (FFT ve mag_env hesaplamaları bittiği yer) ...

        f_mask = (f_env >= 5 & f_env <= 2000);
        y_segment = mag_env(f_mask);
        f_segment = f_env(f_mask);

        % DÜMDÜZ İNTEGRAL (Hala istiyorsan terminale bassın)
        duz_alan = trapz(f_segment, y_segment);
        fprintf('Dosya: %s | Altında Kalan Alan: %.6f\n', dosyalar(i).name, duz_alan);

        % --- PLOT YERİNE AREA ---
        ax_list(i) = subplot(numFiles, 1, i);
        
        % plot yerine area kullanarak altını boyuyoruz
        area(f_segment, y_segment, 'FaceColor', [0.8 0.8 1], 'EdgeColor', 'b'); 
        
        hold on;
        grid on;
        
        % Limitleri çak
        axis(ax_list(i), [0 xFreqLimit 0 yLimEnv]);
        set(ax_list(i), 'YLimMode', 'manual', 'XLimMode', 'manual');
        
        % Alanı grafiğin ortasına bi yere yazdır
        text(xFreqLimit*0.1, yLimEnv*0.8, ['Alan: ', num2str(duz_alan, '%.4f')], ...
            'FontSize', 12, 'FontWeight', 'bold');
            
        ylabel(['Zarf (', dosyalar(i).name, ')'], 'Interpreter', 'none', 'FontSize', 7);
        
        % --- Plotting (Her dosya için bir satır) ---
        ax_list(i) = subplot(numFiles, 1, i);
        plot(f_env, mag_env, 'Color', '#D95319', 'LineWidth', 1);
        
        % Eksen ayarları ve Hard Limit
        grid on;
        axis(ax_list(i), [0 xFreqLimit 0 yLimEnv]);
        set(ax_list(i), 'YLimMode', 'manual', 'XLimMode', 'manual');
        
        ylabel(['Zarf (', dosyalar(i).name, ')'], 'Interpreter', 'none', 'FontSize', 7);
        if i == 1, title('Envelope Spectrum (Arıza İmzaları)'); end
    end
    
    % Hepsini hizala, karşılaştırmak kolay olsun
    linkaxes(ax_list, 'xy');
    
    % Ekranı kapla
    set(fig, 'Units', 'Normalized', 'OuterPosition', [0 0 1 1]);
end