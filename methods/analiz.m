function analiz(dosyaAdi, fs, nStart, nEnd, yMaxHam, yMaxSpec, yMaxCep)
    % Dosya içeriğine bak
    icerik = who('-file', dosyaAdi); 
    
    % İçinde '_DE_time' geçen değişkeni bul
    index = contains(icerik, '_DE_time');
    if any(index)
        degiskenAdi = icerik{find(index, 1)}; % İlk bulduğunu al
    else
        error('%s içinde DE_time bulunamadı!', dosyaAdi);
    end

    % Veriyi yükle
    data = load(dosyaAdi, degiskenAdi);
    raw_signal = data.(degiskenAdi);
    signal = raw_signal(nStart:nEnd);
    
    % --- Geri kalan analiz kodun aynı ---
    L = length(signal);
    t = (0:L-1)/fs;
    figure('Name', [dosyaAdi ' (' degiskenAdi ')']);

    subplot(3,1,1); plot(t, signal); ylim([-yMaxHam yMaxHam]);
    title([dosyaAdi ' - Ham']); grid on;

    subplot(3,1,2); Y = fft(signal); P2 = abs(Y/L); P1 = P2(1:floor(L/2)+1);
    P1(2:end-1) = 2*P1(2:end-1); f = fs*(0:(L/2))/L;
    plot(f, P1); ylim([0 yMaxSpec]); title('Spektrum'); grid on;

    % 3. Kepstrum (rceps)
    c = rceps(signal);
    
    % --- KRİTİK MÜDAHALE: 0. İNDEXİ SIFIRLIYORUZ ---
    % O 1'e vuran dev piki yok ediyoruz ki senin sınırların geçerli olsun
    c(1) = 0; 
    
    quefrency = (0:length(c)-1)/fs;

    subplot(3,1,3);
    % Artık 1. örnekten (0 saniye) itibaren her şeyi çizdiriyoruz
    plot(quefrency(1:floor(end/2)), c(1:floor(end/2))); 
    
    title(['Kepstrum - ' dosyaAdi]);
    xlabel('Quefrency (s)'); ylabel('Genlik');
    
    % Senin belirlediğin genlik sınırında çakılı kalır
    ylim([-yMaxCep yMaxCep]); 
    grid on;
end