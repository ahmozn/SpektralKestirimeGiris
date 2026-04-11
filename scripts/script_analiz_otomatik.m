dosyalar = {'IR021_0.mat','IR021_1.mat','IR021_2.mat','IR021_3.mat'};

for i = 1:length(dosyalar)
    % Her dosya için en "belalı" 1000 örneği bulup grafiğini açar
    analiz_otomatik(dosyalar{i}, 12000, 1000, 5); 
end