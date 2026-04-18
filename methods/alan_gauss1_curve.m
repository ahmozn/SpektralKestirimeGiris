function alan_gauss1_curve(x,y,dosyaAdi)
% 1. Sütun vektörüne zorla
    x = x(:); 
    y = y(:);
    
    % 2. Analiz Aralığı (1-1000 Hz)
    idx = (x >= 1 & x <= 300);
    x_sub = x(idx);
    y_sub = y(idx);
    
    % Gauss fiti bazen başlangıç noktası ister, Normalize bu işi kolaylaştırır
    opts = fitoptions('gauss1');
    opts.Normalize = 'on'; 
    
    try
        % 3. 'gauss1' Fit İşlemi (Çan Eğrisi)
        [fitresult, gof] = fit(x_sub, y_sub, 'gauss1', opts);
        
        % 4. Alan Hesabı (İntegral)
        % Fit edilen çan eğrisinin altındaki alanı hesaplıyoruz
        y_fit = feval(fitresult, x_sub);
        alan = trapz(x_sub, y_fit);
        
        % Sonuçları Bas
        fprintf('%.4f\n', alan);
        
    catch ME
        fprintf('Hata: %s dosyasında fit yapılamadı. Mesaj: %s\n', dosyaAdi, ME.message);
    end
end