%% CWRU Otomatik Analiz ve Workspace Aktarımı
fs = 12000;
nStart = 5000;
nEnd = 5999;
% Limitler (Görselleştirme için)
yMaxHam = 3;   
yMaxSpec = 0.5;
yMaxCep = 0.5; 

% Klasördeki dosyaları tara
tumDosyalar = [dir('Normal_0.mat'); dir('IR0*.mat')];

for i = 1:length(tumDosyalar)
    dosyaAdi = tumDosyalar(i).name;
    
    % 1. Değişkeni otomatik bul (X097_DE_time vb.)
    icerik = who('-file', dosyaAdi);
    idx = contains(icerik, '_DE_time');
    if ~any(idx), continue; end
    degiskenAdi = icerik{find(idx, 1)};
    
    % Veriyi yükle
    dataStruct = load(dosyaAdi, degiskenAdi);
    signal = dataStruct.(degiskenAdi);
    L = length(signal);
    
    % 2. Zaman ve Frekans Eksenleri
    t = (0:L-1)/fs; 
    f = fs*(0:(L/2))/L;
    
    % 3. FFT (Spektrum) Hesaplama
    Y = fft(signal);
    P2 = abs(Y/L);
    P1 = P2(1:L/2+1);
    P1(2:end-1) = 2*P1(2:end-1);
    
    % 4. Kepstrum Hesaplama (Quefrency)
    c = rceps(signal);
    quefrency = (0:length(c)-1)/fs;
    
    % --- PLOTLAMA ---
    figure('Name', [dosyaAdi ' Analizi']);
    
    % Subplot 1: Ham İşaret (Hocanın "zamana çevir" dediği)
    subplot(3,1,1);
    plot(t(nStart:nEnd), signal(nStart:nEnd));
    title([dosyaAdi ' - Ham İşaret (Time Domain)']);
    xlabel('Zaman (s)'); ylabel('Genlik'); grid on;
    ylim([-yMaxHam yMaxHam]);

    % Subplot 2: Genlik Spektrumu
    subplot(3,1,2);
    plot(f, P1);
    title('Genlik Spektrumu (Frekans Domain)');
    xlabel('Frekans (Hz)'); ylabel('|P1(f)|'); grid on;
    ylim([0 yMaxSpec]);

    % Subplot 3: Kepstrum
    subplot(3,1,3);
    plot(quefrency(2:500), c(2:500)); 
    title('Kepstrum Analizi');
    xlabel('Quefrency (s)'); ylabel('Genlik'); grid on;
    ylim([-yMaxCep yMaxCep]);
    
    % --- WORKSPACE AKTARIMI ---
    % Prefix belirle (Normal ise 'normal', değilse 'IRxxx')
    if contains(dosyaAdi, 'Normal', 'IgnoreCase', true)
        prefix = 'normal';
    else
        sayiKismi = regexp(dosyaAdi, '\d+', 'match');
        prefix = ['IR', sayiKismi{1}];
    end
    
    % Curve fitting vs. için verileri workspace'e pasla
    assignin('base', ['x_', prefix], t(nStart:nEnd));
    assignin('base', ['y_', prefix], signal(nStart:nEnd));
    
    fprintf('%s dosyası işlendi, x_%s ve y_%s workspace''e atıldı.\n', dosyaAdi, prefix, prefix);
end