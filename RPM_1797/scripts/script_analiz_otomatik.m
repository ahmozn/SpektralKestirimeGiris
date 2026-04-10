dosyalar = {'Normal_0.mat', 'IR007_0.mat', 'IR014_0.mat', 'IR021_0.mat', 'IR028_0.mat'};

for i = 1:length(dosyalar)
    % Her dosya için en "belalı" 1000 örneği bulup grafiğini açar
    analiz_otomatik(dosyalar{i}, 12000, 1000, 5); 
end