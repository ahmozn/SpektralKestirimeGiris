function analiz_otomatik(dosyaAdi, type, fs, windowSize, yMaxHam)
    % --- Veri Yükleme ---
    icerik = who('-file', dosyaAdi); 
    index = contains(icerik, type);
    if ~any(index), return; end % Field yoksa çık
    degiskenAdi = icerik{find(index, 1)};
    data = load(dosyaAdi, degiskenAdi);
    raw_data = data.(degiskenAdi);
    
    % --- AKILLI SEÇİM ---
    [signal, startIdx] = find_best_segment(raw_data, windowSize);
    endIdx = startIdx + windowSize - 1;
    
    % --- DİNAMİC NAMING & MAPPING ---
    % x (Hasar Tipi) belirleme
    if contains(dosyaAdi, 'Normal'), x = '0';
    elseif contains(dosyaAdi, '007'), x = '1';
    elseif contains(dosyaAdi, '014'), x = '2';
    elseif contains(dosyaAdi, '021'), x = '3';
    elseif contains(dosyaAdi, '028'), x= '4';
    else, x = 'X'; end
    
    % y (Beygir Gücü) belirleme
    y_tokens = extractBetween(dosyaAdi, "_", ".");
    y = y_tokens{1};
    
    % Target Name: Hasarx_yHP_type_sizeornek.mat
    % 'type' parametresi 'DE_time' veya 'FE_time' olarak geliyor zaten
    clean_type = strrep(type, '_time', ''); % İsimde sadece DE veya FE kalsın diye
    targetName = sprintf('Hasar%s_%sHP_%s_%dornek.mat', x, y, clean_type, windowSize);
    
    % --- SLICE AND SAVE ---
    % Artık startIdx ve endIdx elimizde, doğrudan gömüyoruz
    slice_and_save(dosyaAdi, targetName, degiskenAdi, startIdx, endIdx);
    
    % --- İstatistikler & Terminal ---
    f = get_bearing_features(signal);
    fprintf('\n>>> İŞLENDİ: %s -> %s\n', dosyaAdi, targetName);
    fprintf('Segment: %d - %d | RMS: %.4f | KURT: %.4f\n', startIdx, endIdx, f.rms_val, f.kurt_val);

    % --- Görselleştirme ---
    %t = (0:windowSize-1)/fs;
    %figure('Name', ['Oto-Analiz: ' dosyaAdi]);
    %plot(t, signal); grid on; ylim([-yMaxHam yMaxHam]);
    %title(sprintf('%s [%d-%d]\nRMS: %.3f | Kurt: %.3f', ...
    %      targetName, startIdx, endIdx, f.rms_val, f.kurt_val));
end