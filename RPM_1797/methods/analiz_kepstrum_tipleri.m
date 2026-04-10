function analiz_kepstrum_tipleri(dosyaAdi, fs, yMaxCeps)
    % Veriyi yükle
    dataStruct = load(dosyaAdi);
    fNames = fieldnames(dataStruct);
    signal = dataStruct.(fNames{1});
    
    % Sinyal işleme
    signal = signal - mean(signal); 
    N = length(signal);
    t_quefrency = (0:N-1)/fs; 
    
    % --- Hesaplamalar ---
    % Power Cepstrum
    p_ceps = abs(ifft(log(abs(fft(signal)) + eps))).^2;
    % Real Cepstrum
    r_ceps = real(ifft(log(abs(fft(signal)) + eps)));
    % Complex Cepstrum
    spec_c = fft(signal);
    log_spec_c = log(abs(spec_c) + eps) + 1i*unwrap(angle(spec_c));
    c_ceps = real(ifft(log_spec_c));
    
    % --- Görselleştirme ---
    % '1' numaralı figürü kullan, varsa içini temizle (clf)
    figure(1); clf;
    set(gcf, 'Color', 'w', 'Name', ['Analiz: ' dosyaAdi]);
    
    % Power Cepstrum
    subplot(3,1,1);
    plot(t_quefrency, p_ceps, 'Color', '#D95319');
    title(['Power Cepstrum: ', fNames{1}]);
    grid on; xlim([0 t_quefrency(end)/2]);
    ylim([0 yMaxCeps]); % <--- Sabit Aralık
    
    % Real Cepstrum
    subplot(3,1,2);
    plot(t_quefrency, r_ceps, 'Color', '#0072BD');
    title('Real Cepstrum');
    grid on; xlim([0 t_quefrency(end)/2]);
    ylim([-yMaxCeps yMaxCeps]); % Real ve Complex eksiye düşebilir
    
    % Complex Cepstrum
    subplot(3,1,3);
    plot(t_quefrency, c_ceps, 'Color', '#77AC30');
    title('Complex Cepstrum');
    xlabel('Quefrency (s)'); grid on; 
    xlim([0 t_quefrency(end)/2]);
    ylim([-yMaxCeps yMaxCeps]); % <--- Sabit Aralık
    
    drawnow; % Grafiği anında güncelle
end