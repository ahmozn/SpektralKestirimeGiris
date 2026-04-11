%% Rulman Spektral Analiz - Fixed Scale & Multi-Method

% --- Ayarlar ---
anaKlasor = 'RPM_1797'; 
maskeler = {'*DE_1000ornek.mat', '*FE_1000ornek.mat'};
pencereIsimleri = {'Drive End (DE) Spektral Analiz', 'Fan End (FE) Spektral Analiz'};
fs = 12000;
L = 1000;
xFreqLimit = 6000;

% --- Manuel Y-Ekseni Limitleri (dB cinsinden) ---
% Bu değerleri ilk çalıştırmadan sonra göz kararı optimize edebilirsin
yLimWelch = [-115, -25];  % Welch için min, max
yLimBurg  = [-130, -25];  % Burg için min, max
yLimMusic = [-20, 45];  % MUSIC genelde daha yüksek değerler döndürür

for m = 1:length(maskeler)
    dosyaYolu = fullfile(anaKlasor, maskeler{m});
    dosyalar = dir(dosyaYolu);
    numFiles = length(dosyalar);
    if numFiles == 0, continue; end
    
    fig = figure('Name', pencereIsimleri{m}, 'Color', 'w');
    ax_list = []; % Eksenleri toplamak için
    
    for i = 1:numFiles
        % 1. Veri Yükleme
        tamYol = fullfile(dosyalar(i).folder, dosyalar(i).name);
        dataStruct = load(tamYol);
        fNames = fieldnames(dataStruct);
        signal = detrend(dataStruct.(fNames{1})(1:L), 'constant');
        
        % 2. Yöntemler
        [pw, fw] = pwelch(signal, hamming(256), 128, 1024, fs);
        [pb, fb] = pburg(signal, 45, 1024, fs);
        [pm, fm] = pmusic(signal, [10 12], 1024, fs);
        
        % 3. Plot ve Scale Ayarları
        
        % --- Welch Sütunu ---
        ax_w = subplot(numFiles, 3, (i-1)*3 + 1);
        plot(fw, 10*log10(pw), 'Color', 'k'); grid on;
        ylim(yLimWelch); xlim([0 xFreqLimit]);
        ylabel([dosyalar(i).name], 'Interpreter', 'none', 'FontSize', 7);
        if i == 1, title('Welch (Fixed Scale)'); end
        
        % --- Burg Sütunu ---
        ax_b = subplot(numFiles, 3, (i-1)*3 + 2);
        plot(fb, 10*log10(pb), 'Color', 'r', 'LineWidth', 1); grid on;
        ylim(yLimBurg); xlim([0 xFreqLimit]);
        if i == 1, title('Burg (Fixed Scale)'); end
        
        % --- MUSIC Sütunu ---
        ax_m = subplot(numFiles, 3, (i-1)*3 + 3);
        plot(fm, 10*log10(pm), 'Color', 'b', 'LineWidth', 1); grid on;
        ylim(yLimMusic); xlim([0 xFreqLimit]);
        if i == 1, title('MUSIC (Fixed Scale)'); end
        
        % Eksenleri grupla (Opsiyonel: Zoom yapınca hepsi kaysın istersen)
        ax_list = [ax_list, ax_w, ax_b, ax_m];
    end
    
    % Aynı sütundaki eksenleri birbirine bağla (Yatay kaydırma için)
    linkaxes(ax_list, 'x'); 
    
    % Ekranı kapla
    set(fig, 'Units', 'Normalized', 'OuterPosition', [0 0 1 1]);
end