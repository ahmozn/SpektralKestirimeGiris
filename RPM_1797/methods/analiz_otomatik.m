function analiz_otomatik(dosyaAdi, fs, windowSize, yMaxHam)
    % Veriyi yükle
    icerik = who('-file', dosyaAdi); 
    index = contains(icerik, '_DE_time');
    degiskenAdi = icerik{find(index, 1)};
    data = load(dosyaAdi, degiskenAdi);
    raw_data = data.(degiskenAdi);
    
    % --- AKILLI SEÇİM ---
    % En iyi 1000 örneği otomatik buluyoruz
    [signal, startIdx] = find_best_segment(raw_data, windowSize);
    endIdx = startIdx + windowSize - 1;
    
    % --- İstatistikleri Hesapla ---
    f = get_bearing_features(signal);
    
    % Terminale Bas
    fprintf('\n>>> DOSYA: %s (Oto-Segment: %d-%d)\n', dosyaAdi, startIdx, endIdx);
    fprintf('RMS: %.4f | KURT: %.4f | P2P: %.4f\n', f.rms_val, f.kurt_val, f.p2p_val);

    % --- Görselleştirme ---
    t = (0:windowSize-1)/fs;
    figure('Name', ['Oto-Analiz: ' dosyaAdi]);
    plot(t, signal); grid on; ylim([-yMaxHam yMaxHam]);
    title(sprintf('%s [%d-%d]\nRMS: %.3f | Kurt: %.3f | P2P: %.3f', ...
          dosyaAdi, startIdx, endIdx, f.rms_val, f.kurt_val, f.p2p_val));
    xlabel('Zaman (s)'); ylabel('İvme (g)');
end