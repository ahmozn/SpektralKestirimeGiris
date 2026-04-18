function ndi = calculate_ndi(freqs, amps, fc, bandwidth, harmonics)
    % freqs: x ekseni (Hz)
    % amps:  y ekseni (Genlik)
    % fc:    Rulmanın karakteristik hata frekansı (BPFO vb.)
    % bandwidth: Frekans etrafındaki toplama aralığı (Örn: 5 Hz)
    % harmonics: Kaç harmonik toplansın? (Örn: 3 veya 5)

    fault_energy = 0;
    
    for n = 1:harmonics
        target_f = n * fc;
        
        % Hedef frekansın etrafındaki bölgeyi bul (Masking)
        idx = (freqs >= (target_f - bandwidth)) & (freqs <= (target_f + bandwidth));
        
        % Eğer o aralıkta veri varsa integralini alıp ekle
        if any(idx)
            % MATLAB'in trapz fonksiyonu yamuksal integral alır, tam senin kalem
            fault_energy = fault_energy + trapz(freqs(idx), amps(idx));
        end
    end

    % Normalizasyon: Tüm spektrumun integraline böl
    % Bu sayede farklı rulmanlardaki genlik farkı normalize olur
    total_energy = trapz(freqs, amps);
    
    if total_energy == 0
        ndi = 0;
    else
        ndi = fault_energy / total_energy;
    end
end