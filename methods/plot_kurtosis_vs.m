% --- CWRU Rulman Arıza Özellikleri: Manuel vs. Otomatik Kıyaslama ---
% Tek Figür, 6 Panel (2x3 Matrix)

% 1. Veri Hazırlığı
labels = {'Normal', 'IR007', 'IR014', 'IR021', 'IR028'};
% Manuel (5000-5999)
rms_m = [0.0709, 0.2930, 0.2037, 0.4869, 0.8733];
kurt_m = [2.8838, 5.7165, 25.1184, 6.5877, 3.1199];
p2p_m = [0.4214, 2.6849, 3.2908, 4.9157, 5.7304];

% Otomatik (Akıllı Seçici)
rms_o = [0.0751, 0.2949, 0.2245, 0.5706, 0.9044];
kurt_o = [3.2962, 6.1035, 26.8709, 9.1491, 3.7537];
p2p_o = [0.5320, 2.9973, 3.9451, 7.1183, 7.7144];

% 2. Görselleştirme
figure('Name', 'Manuel vs Otomatik Segmentasyon Kıyaslaması', 'Position', [50 50 1400 800]);

% --- ÜST SATIR: MANUEL ANALİZ (ESKİ) ---
subplot(2,3,1); bar(rms_m, 'FaceColor', [0.6 0.8 0.6]); title('RMS (Manuel)'); 
grid on; set(gca, 'XTickLabel', labels); ylim([0 1]); add_val(rms_m);

subplot(2,3,2); bar(kurt_m, 'FaceColor', [0.9 0.7 0.7]); title('Kurtosis (Manuel)'); 
grid on; set(gca, 'XTickLabel', labels); ylim([0 30]); add_val(kurt_m);

subplot(2,3,3); bar(p2p_m, 'FaceColor', [0.7 0.7 0.9]); title('Pk2Pk (Manuel)'); 
grid on; set(gca, 'XTickLabel', labels); ylim([0 8]); add_val(p2p_m);

% --- ALT SATIR: OTOMATİK ANALİZ (YENİ) ---
subplot(2,3,4); bar(rms_o, 'FaceColor', [0.2 0.6 0.2]); title('RMS (Otomatik)'); 
grid on; set(gca, 'XTickLabel', labels); ylim([0 1]); add_val(rms_o);

subplot(2,3,5); bar(kurt_o, 'FaceColor', [0.8 0.2 0.2]); title('Kurtosis (Otomatik)'); 
grid on; set(gca, 'XTickLabel', labels); ylim([0 30]); add_val(kurt_o);

subplot(2,3,6); bar(p2p_o, 'FaceColor', [0.2 0.2 0.8]); title('Pk2Pk (Otomatik)'); 
grid on; set(gca, 'XTickLabel', labels); ylim([0 8]); add_val(p2p_o);

sgtitle('CWRU Rulman Analizi: Manuel (Üst) vs Akıllı Segmentasyon (Alt)');

% --- Değer Yazdırma Fonksiyonu ---
function add_val(data)
    h = gca().Children(1); xt = h.XEndPoints; yt = h.YEndPoints;
    text(xt, yt, string(data), 'Horiz','center', 'Vert','bottom', 'FontWeight','bold', 'FontSize', 8);
end