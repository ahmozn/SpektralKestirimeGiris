% --- Ayarlar ---
maskeler = {'*DE_1000ornek.mat', '*FE_1000ornek.mat'};
pencereIsimleri = {'DE Faz Analizi', 'FE Faz Analizi'};
fs = 12000;

% --- Manuel Limitler (Burayı kendine göre ayarla) ---
yLimMag = 110;         
yLimPhaseMin = -150;   
yLimPhaseMax = 50;     
xFreqLimit = 6000;     

for m = 1:length(maskeler)
    dosyalar = dir(maskeler{m});
    numFiles = length(dosyalar);
    if numFiles == 0, continue; end
    
    fig = figure('Name', pencereIsimleri{m}, 'Color', 'w');
    ax_mag = []; ax_phase = []; % Eksenleri toplamak için
    
    for i = 1:numFiles
        dataStruct = load(dosyalar(i).name);
        fNames = fieldnames(dataStruct);
        signal = dataStruct.(fNames{1});
        signal = signal - mean(signal); 
        
        L = length(signal);
        f = (0:(L/2)) * (fs/L);
        X = fft(signal);
        X_half = X(1:L/2+1);
        mag = abs(X_half);
        
        % Phase Jitter Temizliği
        X_half(mag < max(mag)*0.01) = 0; 
        phase = unwrap(angle(X_half));
        
        % --- Magnitude Plot ---
        ax_mag(i) = subplot(numFiles, 2, (i-1)*2 + 1);
        plot(f, mag, 'b');
        grid on; hold on;
        % Eksenleri dondur
        axis(ax_mag(i), [0 xFreqLimit 0 yLimMag]);
        set(ax_mag(i), 'YLimMode', 'manual', 'XLimMode', 'manual');
        ylabel(['Mag (', dosyalar(i).name, ')'], 'Interpreter', 'none', 'FontSize', 7);
        
        % --- Phase Plot ---
        ax_phase(i) = subplot(numFiles, 2, (i-1)*2 + 2);
        plot(f, phase, 'r');
        grid on; hold on;
        % Eksenleri dondur
        axis(ax_phase(i), [0 xFreqLimit yLimPhaseMin yLimPhaseMax]);
        set(ax_phase(i), 'YLimMode', 'manual', 'XLimMode', 'manual');
        ylabel('Phase (Rad)');
    end
    
    % Tüm subplotları birbirine zincirle (Biri değişirse hepsi değişir)
    linkaxes(ax_mag, 'xy');
    linkaxes(ax_phase, 'xy');
    
    set(fig, 'Units', 'Normalized', 'OuterPosition', [0 0 1 1]);
end