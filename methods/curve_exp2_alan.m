function curve_exp2_alan(x, y, dosyaAdi)
    x = x(:); y = y(:);
    % Analiz aralığı (1-6000 Hz)
    f_min = 1; f_max = 6000;
    idx = (x >= f_min & x <= f_max);
    x_sub = x(idx);
    y_sub = y(idx);
    
    opts = fitoptions('exp2');
    opts.Normalize = 'on'; 
    
    try
        [fitresult, ~] = fit(x_sub, y_sub, 'exp2', opts);
        y_fit = feval(fitresult, x_sub);
        
        % 1. Peak Değeri
        [max_val, ~] = max(y_fit);
        
        % 2. Alan Hesabı (İntegral)
        % fitresult fonksiyonunun f_min ile f_max arasındaki integralini alır
        alan = integrate(fitresult, f_max, f_min);
        
        % Görselleştirme
        hold on;
        plot(x_sub, y_fit, 'r-', 'LineWidth', 1.5); 
        
        % Başlığa bilgileri bas
        current_title = get(get(gca,'title'),'String');
        title(sprintf('%s\nPeak: %.4f | Area: %.2f', current_title, max_val, alan), 'FontSize', 7);
        
        % Konsola da yazdıralım, lazım olur
        fprintf('%s -> Peak: %.4f, Area: %.2f\n', dosyaAdi, max_val, alan);
        
    catch ME
        fprintf('Hata: %s -> %s\n', dosyaAdi, ME.message);
    end
end