function alan_exp2_curve(x,y,dosyaAdi)
% 1. Sütun vektörüne zorla
    x = x(:); 
    y = y(:);
    
    % 2. Analiz Aralığı (Örn: 1-500 Hz)
    idx = (x >= 1 & x <= 1000);
    x_sub = x(idx);
    y_sub = y(idx);
    
    % NaN hatasını ve patlamayı önlemek için fit ayarları
    opts = fitoptions('exp2');
    opts.Normalize = 'on'; % Veriyi ölçekle, NaN üretimini durdur
    
    try
        % 3. 'exp2' Fit İşlemi (a*exp(b*x) + c*exp(d*x))
        [fitresult, gof] = fit(x_sub, y_sub, 'exp2', opts);
        
        % Katsayıları çek (a, b, c, d)
        a = fitresult.a;
        b = fitresult.b;
        c = fitresult.c;
        d = fitresult.d;
        
        % 4. Alan Hesabı (İntegral)
        % Normalize açıkken feval kullanarak temizlenmiş eğri üzerinden alan almak en garantisidir
        y_fit = feval(fitresult, x_sub);
        alan = trapz(x_sub, y_fit);
        
        % Sonuçları Bas (Senin istediğin formatta)
        fprintf('%.4f\n', alan);
        
    catch ME
        fprintf('Hata: %s dosyasında fit yapılamadı. Mesaj: %s\n', dosyaAdi, ME.message);
    end
end