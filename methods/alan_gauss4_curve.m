function alan_gauss4_curve(x,y,dosyaAdi)
% 1. Sütun vektörüne zorla
    x = x(:); 
    y = y(:);
    
    % 2. Analiz Aralığı (1-1000 Hz)
    idx = (x >= 1 & x <= 200);
    x_sub = x(idx);
    y_sub = y(idx);
    
    % gauss4 çok fazla parametre (12 tane) içerdiği için Normalize şart
    opts = fitoptions('gauss4');
    opts.Normalize = 'on'; 
    
    try
        % 3. 'gauss4' Fit İşlemi (4'lü Çan Eğrisi Toplamı)
        [fitresult, gof] = fit(x_sub, y_sub, 'gauss4', opts);
        
        % 4. Alan Hesabı (İntegral)
        % 4 tane piki kapsayan toplam eğrinin altındaki alanı hesaplıyoruz
        y_fit = feval(fitresult, x_sub);
        alan = trapz(x_sub, y_fit);
        
        % Sonuçları Bas
        fprintf('%.4f\n', alan);
        
    catch ME
        fprintf('Hata: %s dosyasında fit yapılamadı. Mesaj: %s\n', dosyaAdi, ME.message);
    end
end