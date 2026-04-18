function alan_gauss2_curve(x,y,dosyaAdi)
% 1. Sütun vektörüne zorla
    x = x(:); 
    y = y(:);
    
    % 2. Analiz Aralığı (1-1000 Hz yerine verdiğin 1-300 Hz aralığını korudum)
    idx = (x >= 1 & x <= 1500);
    x_sub = x(idx);
    y_sub = y(idx);
    
    % gauss2 fiti için Normalize ayarı kritik, patlamayı önler
    opts = fitoptions('gauss2');
    opts.Normalize = 'on'; 
    
    try
        % 3. 'gauss2' Fit İşlemi (İki Çan Eğrisi Toplamı)
        [fitresult, gof] = fit(x_sub, y_sub, 'gauss2', opts);
        
        % 4. Alan Hesabı (İntegral)
        % İki piki de kapsayan toplam eğrinin altındaki alanı hesaplıyoruz
        y_fit = feval(fitresult, x_sub);
        alan = trapz(x_sub, y_fit);
        
        % Sonuçları Bas
        fprintf('%.4f\n', alan);
        
    catch ME
        fprintf('Hata: %s dosyasında fit yapılamadı. Mesaj: %s\n', dosyaAdi, ME.message);
    end
end