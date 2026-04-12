%% Rulman Spektral Analiz - Fixed Scale & Multi-Method

% --- Ayarlar ---
anaKlasor = 'RPM_1797'; 
maskeler = {'*DE_1000ornek.mat', '*FE_1000ornek.mat'};
pencereIsimleri = {'Drive End (DE) Spektral Analiz', 'Fan End (FE) Spektral Analiz'};
fs = 12000;
L = 1000;
xFreqLimit = 2000;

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
    
    for i = 1:numFiles
        % 1. Veri Yükleme
        tamYol = fullfile(dosyalar(i).folder, dosyalar(i).name);
        dataStruct = load(tamYol);
        fNames = fieldnames(dataStruct);
        signal = detrend(dataStruct.(fNames{1})(1:L), 'constant');
        
        % 2. Yöntemler (PSD hesapla)
        [pw, fw] = pwelch(signal, hamming(256), 128, 1024, fs);
        [pb, fb] = pburg(signal, 45, 1024, fs);
        [pm, fm] = pmusic(signal, [10 12], 1024, fs);
        
        % 3. Spektral Enerji Hesaplama (0-2000 Hz arası alan)
        % Integral alırken sadece xFreqLimit'e kadar olan kısmı baz alıyoruz
        idx = fw <= xFreqLimit;
        enerjiWelch = trapz(fw(idx), pw(idx));
        enerjiBurg  = trapz(fb(idx), pb(idx));
        enerjiMusic = trapz(fm(idx), pm(idx));
        
        % --- Plotlama ve Değerleri Yazdırma ---
        
        % Welch
        subplot(numFiles, 3, (i-1)*3 + 1);
        plot(fw, 10*log10(pw), 'k'); grid on; ylim(yLimWelch); xlim([0 xFreqLimit]);
        text(xFreqLimit*0.05, yLimWelch(2)-10, sprintf('E: %.4f', enerjiWelch), 'Color', 'k', 'FontWeight', 'bold');
        ylabel([dosyalar(i).name], 'Interpreter', 'none', 'FontSize', 7);
        if i == 1, title('Welch (Energy Index)'); end
        
        % Burg
        subplot(numFiles, 3, (i-1)*3 + 2);
        plot(fb, 10*log10(pb), 'r'); grid on; ylim(yLimBurg); xlim([0 xFreqLimit]);
        text(xFreqLimit*0.05, yLimBurg(2)-10, sprintf('E: %.4f', enerjiBurg), 'Color', 'r', 'FontWeight', 'bold');
        if i == 1, title('Burg (Energy Index)'); end
        
        % MUSIC
        subplot(numFiles, 3, (i-1)*3 + 3);
        plot(fm, 10*log10(pm), 'b'); grid on; ylim(yLimMusic); xlim([0 xFreqLimit]);
        text(xFreqLimit*0.05, yLimMusic(2)-10, sprintf('E: %.4f', enerjiMusic), 'Color', 'b', 'FontWeight', 'bold');
        if i == 1, title('MUSIC (Energy Index)'); end
    end
    set(fig, 'Units', 'Normalized', 'OuterPosition', [0 0 1 1]);
end