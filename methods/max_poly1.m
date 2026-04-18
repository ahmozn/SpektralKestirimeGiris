function alan_poly1(x,y,dosyaAdi)
% 1. Sütun vektörüne zorla
    x = x(:); 
    y = y(:);
    
    % 2. Analiz Aralığı (1-1000 Hz)
    idx = (x >= 1 & x <= 1000);
    x_sub = x(idx);
    y_sub = y(idx);
    
    try
        % 3. 'poly1' Fit İşlemi (f(x) = p1*x + p2)
        [fitresult, gof] = fit(x_sub, y_sub, 'poly1');
        
        % 4. Max Değer Hesabı
        % Lineer fitte max değer ya başlangıçtadır ya da sonda (doğrunun eğimine göre)
        y_fit = feval(fitresult, x_sub);
        maksimum_deger = max(y_fit);
        
        % Sonuçları Bas
        fprintf('%.4f\n', maksimum_deger);
        
    catch ME
        fprintf('Hata: %s dosyasında fit yapılamadı. Mesaj: %s\n', dosyaAdi, ME.message);
    end
end