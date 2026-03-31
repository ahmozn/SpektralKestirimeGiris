function analiz_rms_kurt_pk2pk(dosyaAdi, fs, nStart, nEnd, yMaxHam)
    % Veriyi yükle
    icerik = who('-file', dosyaAdi); 
    index = contains(icerik, '_DE_time');
    
    if any(index)
        degiskenAdi = icerik{find(index, 1)};
    else
        error('%s içinde DE_time bulunamadı!', dosyaAdi);
    end
    
    data = load(dosyaAdi, degiskenAdi);
    signal = data.(degiskenAdi)(nStart:nEnd);
    
    % --- Özellik Çıkarımı ---
    % methods klasöründeki fonksiyonu kullanıyoruz
    f = get_bearing_features(signal);
    
    % Terminale Okunaklı Bas
    fprintf('\n>>> DOSYA: %s\n', dosyaAdi);
    fprintf('RMS      : %.4f (Enerji seviyesi)\n', f.rms_val);
    fprintf('KURTOSIS : %.4f (Darbe sivriliği)\n', f.kurt_val);
    fprintf('PK2PK    : %.4f (Maksimum genlik farkı)\n', f.p2p_val);
    fprintf('--------------------------------------\n');

    % --- Görselleştirme ---
    L = length(signal);
    t = (0:L-1)/fs;
    
    figure('Name', ['Analiz: ' dosyaAdi]);
    plot(t, signal, 'Color', [0.2 0.4 0.6]); 
    grid on;
    ylim([-yMaxHam yMaxHam]);
    
    % Grafik başlığına teknik verileri çakıyoruz
    title_str = sprintf('%s\nRMS: %.3f | Kurtosis: %.3f | Pk2Pk: %.3f', ...
                        dosyaAdi, f.rms_val, f.kurt_val, f.p2p_val);
    title(title_str);
    xlabel('Zaman (s)');
    ylabel('İvme (g)');
end