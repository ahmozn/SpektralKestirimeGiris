function alan_exp1_curve(x,y,dosyaAdi)
% 1. Kod ortamında fit nesnesini oluştur (Çizdirme yapmaz)
% 'exp1' -> a*exp(b*x) modelidir
x=x(:);
[fitresult, gof] = fit(x, y, 'exp1');

% 2. Eğrinin katsayılarını çek
a = fitresult.a;
b = fitresult.b;

% 3. Eğri altında kalan alanı hesapla (İntegral)
% Başlangıçtan sona kadar olan toplam alanı verir
% Matematiksel olarak: integral(a*exp(b*x)) dx
integral_fonksiyonu = @(t) a * exp(b * t);
toplam_egri_alani = integral(integral_fonksiyonu, x(1), x(end));

% 4. Alternatif: Her nokta için "temizlenmiş" (smoothed) değerleri al
temiz_y_degerleri = feval(fitresult, x);

%fprintf('Dosya: %s',dosyaAdi);
%fprintf('Model R2 Değeri: %.4f\n', gof.rsquare);
%fprintf('Eğri Altında Kalan Toplam Enerji Alanı: %.4f\n', toplam_egri_alani);
fprintf('%.4f\n',toplam_egri_alani);
end

