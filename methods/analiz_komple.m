% --- Ayarlar ---
fs = 12000;
nStart = 5000;
nEnd = 5999;
yMaxHam = 3;   
yMaxSpec = 0.5;
yMaxCep = 0.5; 

% Klasördeki tüm IR0*.mat ve normal (105.mat gibi) dosyaları bul
dosyalar = dir('IR0*.mat'); 
normalDosya = dir('Normal_0.mat'); % Kendi normal dosya adını buraya yaz
tumDosyalar = [normalDosya; dosyalar];

for i = 1:length(tumDosyalar)
    dosyaAdi = tumDosyalar(i).name;
    
    % 1. Değişkeni otomatik bul ve yükle
    icerik = who('-file', dosyaAdi);
    idx = contains(icerik, '_DE_time');
    if ~any(idx), continue; end % DE_time yoksa atla
    degiskenAdi = icerik{find(idx, 1)};
    
    % 2. Analizi yap ve grafiği çizdir (Eski fonksiyonu çağırıyoruz)
    analiz(dosyaAdi, fs, nStart, nEnd, yMaxHam, yMaxSpec, yMaxCep);
    
    % 3. Curve Fitting için verileri hazırla
    data = load(dosyaAdi, degiskenAdi);
    y_verisi = data.(degiskenAdi)(nStart:nEnd);
    x_verisi = (0:length(y_verisi)-1)/fs;
    
    % 4. Workspace için temiz isim oluştur (IR007, normal vb.)
    if contains(dosyaAdi, 'Normal') % Normal dosya numaran hangisiyse
        prefix = 'normal';
    else
        sayiKismi = regexp(dosyaAdi, '\d+', 'match');
        prefix = ['IR', sayiKismi{1}];
    end
    
    % 5. Değişkenleri Workspace'e Gönder (x_IR007, y_IR007 gibi)
    assignin('base', ['x_', prefix], x_verisi);
    assignin('base', ['y_', prefix], y_verisi);
    
    fprintf('%s hem analiz edildi hem de x_%s/y_%s olarak kaydedildi.\n', dosyaAdi, prefix, prefix);
end