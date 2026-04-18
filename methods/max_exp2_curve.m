function max_exp2_curve(x,y,dosyaAdi)
% 1. Sütun vektörüne zorla
    x = x(:); 
    y = y(:);
    
    % 2. Analiz Aralığı (1-1000 Hz)
    idx = (x >= 1 & x <= 2000);
    x_sub = x(idx);
    y_sub = y(idx);
    
    opts = fitoptions('exp2');
    opts.Normalize = 'on'; 
    
    try
        % 3. 'exp2' Fit İşlemi
        [fitresult, gof] = fit(x_sub, y_sub, 'exp2', opts);
        
        % 4. Max Değer Hesabı
        % Eğrinin (fit edilmiş modelin) bu aralıktaki değerlerini hesapla
        y_fit = feval(fitresult, x_sub);
        
        % Çizginin ulaştığı en yüksek değeri (tepe noktasını) bul
        maksimum_deger = max(y_fit);
        
        % Sonuçları Bas (Senin istediğin formatta)
        fprintf('%.4f\n', maksimum_deger);
        
    catch ME
        fprintf('Hata: %s dosyasında fit yapılamadı. Mesaj: %s\n', dosyaAdi, ME.message);
    end
end