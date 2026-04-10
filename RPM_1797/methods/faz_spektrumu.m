function phase_out = faz_spektrumu(file_name, Fs)
    % Dosyayı yükle
    data = load(file_name);
    fields = fieldnames(data);
    signal = data.(fields{1}); % İçindeki tek değişkeni yakala
    
    L = length(signal);
    f = (0:(L/2)) * (Fs/L);
    
    % FFT bas
    X = fft(signal);
    X_half = X(1:L/2+1);
    
    % Magnitude temizliği (gürültüden faz kaymasın diye)
    mag = abs(X_half);
    X_half(mag < max(mag)*0.01) = 0; 
    
    % Fazı çek
    phase_out = unwrap(angle(X_half));
    
    % Görselleştirme
    figure;
    subplot(2,1,1);
    plot(f, mag, 'LineWidth', 1.5);
    title(['Magnitude: ', fields{1}]); grid on;
    
    subplot(2,1,2);
    plot(f, phase_out, 'r', 'LineWidth', 1.5);
    title('Phase Spectrum (Unwrapped)');
    xlabel('Frekans (Hz)'); ylabel('Radyan'); grid on;
end